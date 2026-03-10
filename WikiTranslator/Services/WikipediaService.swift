import Foundation

actor WikipediaService {
    static let shared = WikipediaService()

    private init() {}

    // MARK: - Suggestions (OpenSearch API)

    func fetchSuggestions(query: String) async throws -> [WikiSuggestion] {
        var components = URLComponents(string: "https://en.wikipedia.org/w/api.php")!
        components.queryItems = [
            URLQueryItem(name: "action", value: "opensearch"),
            URLQueryItem(name: "search", value: query),
            URLQueryItem(name: "limit", value: "6"),
            URLQueryItem(name: "namespace", value: "0"),
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "origin", value: "*"),
        ]

        let (data, _) = try await URLSession.shared.data(from: components.url!)

        // OpenSearch returns: [query, titles[], descriptions[], urls[]]
        let json = try JSONSerialization.jsonObject(with: data) as! [Any]
        let titles = json[1] as? [String] ?? []
        let descriptions = json[2] as? [String] ?? []

        return titles.enumerated().map { index, title in
            WikiSuggestion(
                title: title,
                description: index < descriptions.count ? descriptions[index] : ""
            )
        }
    }

    // MARK: - Translation (Combined query: langlinks + extracts + pageimages)

    func fetchTranslation(title: String, targetLang: String) async throws -> TranslationResult {
        var components = URLComponents(string: "https://en.wikipedia.org/w/api.php")!
        components.queryItems = [
            URLQueryItem(name: "action", value: "query"),
            URLQueryItem(name: "titles", value: title),
            URLQueryItem(name: "prop", value: "langlinks|extracts|pageimages"),
            URLQueryItem(name: "lllang", value: targetLang),
            URLQueryItem(name: "lllimit", value: "1"),
            URLQueryItem(name: "exintro", value: "true"),
            URLQueryItem(name: "explaintext", value: "true"),
            URLQueryItem(name: "exsentences", value: "3"),
            URLQueryItem(name: "pithumbsize", value: "300"),
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "formatversion", value: "2"),
            URLQueryItem(name: "origin", value: "*"),
        ]

        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let response = try JSONDecoder().decode(QueryResponse.self, from: data)

        guard let page = response.query.pages.first, !page.missing else {
            return .noArticle
        }

        let englishUrl = URL(string: "https://en.wikipedia.org/wiki/\(page.title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? page.title)")!
        let englishImage = page.thumbnail?.source.flatMap { URL(string: $0) }
        let englishExtract = page.extract ?? ""

        guard let langlink = page.langlinks?.first else {
            return .noTranslation(TranslationResult.NoTranslation(
                englishTitle: page.title,
                englishUrl: englishUrl,
                englishImage: englishImage
            ))
        }

        let translatedTitle = langlink.title
        let translatedUrl = URL(string: "https://\(targetLang).wikipedia.org/wiki/\(translatedTitle.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? translatedTitle)")!

        // Fetch target language content
        let targetContent = await fetchTargetContent(title: translatedTitle, langCode: targetLang)

        return .found(TranslationResult.FoundTranslation(
            englishTitle: page.title,
            translatedTitle: translatedTitle,
            englishUrl: englishUrl,
            translatedUrl: translatedUrl,
            langCode: targetLang,
            extract: targetContent.extract.isEmpty ? englishExtract : targetContent.extract,
            imageUrl: targetContent.imageUrl ?? englishImage
        ))
    }

    // MARK: - Target Language Content

    private func fetchTargetContent(title: String, langCode: String) async -> (extract: String, imageUrl: URL?) {
        do {
            var components = URLComponents(string: "https://\(langCode).wikipedia.org/w/api.php")!
            components.queryItems = [
                URLQueryItem(name: "action", value: "query"),
                URLQueryItem(name: "titles", value: title),
                URLQueryItem(name: "prop", value: "extracts|pageimages"),
                URLQueryItem(name: "exintro", value: "true"),
                URLQueryItem(name: "explaintext", value: "true"),
                URLQueryItem(name: "exsentences", value: "3"),
                URLQueryItem(name: "pithumbsize", value: "300"),
                URLQueryItem(name: "format", value: "json"),
                URLQueryItem(name: "formatversion", value: "2"),
                URLQueryItem(name: "origin", value: "*"),
            ]

            let (data, _) = try await URLSession.shared.data(from: components.url!)
            let response = try JSONDecoder().decode(QueryResponse.self, from: data)

            guard let page = response.query.pages.first, !page.missing else {
                return ("", nil)
            }

            let imageUrl = page.thumbnail?.source.flatMap { URL(string: $0) }
            return (page.extract ?? "", imageUrl)
        } catch {
            return ("", nil)
        }
    }
}

// MARK: - API Response Models

private struct QueryResponse: Decodable {
    let query: QueryData
}

private struct QueryData: Decodable {
    let pages: [PageData]
}

private struct PageData: Decodable {
    let title: String
    let missing: Bool
    let extract: String?
    let thumbnail: Thumbnail?
    let langlinks: [Langlink]?

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try container.decode(String.self, forKey: .title)
        self.missing = try container.decodeIfPresent(Bool.self, forKey: .missing) ?? false
        self.extract = try container.decodeIfPresent(String.self, forKey: .extract)
        self.thumbnail = try container.decodeIfPresent(Thumbnail.self, forKey: .thumbnail)
        self.langlinks = try container.decodeIfPresent([Langlink].self, forKey: .langlinks)
    }

    enum CodingKeys: String, CodingKey {
        case title, missing, extract, thumbnail, langlinks
    }
}

private struct Thumbnail: Decodable {
    let source: String?
    let width: Int?
    let height: Int?
}

private struct Langlink: Decodable {
    let lang: String
    let title: String

    enum CodingKeys: String, CodingKey {
        case lang
        case title
    }
}
