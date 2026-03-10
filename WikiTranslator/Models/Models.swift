import Foundation

struct Language: Identifiable, Hashable {
    let code: String
    let name: String
    var id: String { code }

    var displayName: String {
        "\(name) (\(code))"
    }

    static let all: [Language] = [
        Language(code: "tr", name: "Turkish"),
        Language(code: "ar", name: "Arabic"),
        Language(code: "zh", name: "Chinese"),
        Language(code: "cs", name: "Czech"),
        Language(code: "da", name: "Danish"),
        Language(code: "nl", name: "Dutch"),
        Language(code: "fi", name: "Finnish"),
        Language(code: "fr", name: "French"),
        Language(code: "de", name: "German"),
        Language(code: "el", name: "Greek"),
        Language(code: "he", name: "Hebrew"),
        Language(code: "hi", name: "Hindi"),
        Language(code: "hu", name: "Hungarian"),
        Language(code: "id", name: "Indonesian"),
        Language(code: "it", name: "Italian"),
        Language(code: "ja", name: "Japanese"),
        Language(code: "ko", name: "Korean"),
        Language(code: "ms", name: "Malay"),
        Language(code: "no", name: "Norwegian"),
        Language(code: "fa", name: "Persian"),
        Language(code: "pl", name: "Polish"),
        Language(code: "pt", name: "Portuguese"),
        Language(code: "ro", name: "Romanian"),
        Language(code: "ru", name: "Russian"),
        Language(code: "es", name: "Spanish"),
        Language(code: "sv", name: "Swedish"),
        Language(code: "th", name: "Thai"),
        Language(code: "uk", name: "Ukrainian"),
        Language(code: "ur", name: "Urdu"),
        Language(code: "vi", name: "Vietnamese"),
    ]
}

struct WikiSuggestion: Identifiable {
    let title: String
    let description: String
    var id: String { title }
}

enum TranslationResult {
    case found(FoundTranslation)
    case noTranslation(NoTranslation)
    case noArticle
    case error(String)

    struct FoundTranslation {
        let englishTitle: String
        let translatedTitle: String
        let englishUrl: URL
        let translatedUrl: URL
        let langCode: String
        let extract: String
        let imageUrl: URL?
    }

    struct NoTranslation {
        let englishTitle: String
        let englishUrl: URL
        let englishImage: URL?
    }
}
