import SwiftUI

struct TranslationResultView: View {
    let result: TranslationResult
    let languageName: String

    var body: some View {
        VStack(spacing: 0) {
            // Amber accent bar
            BookTheme.accentGradient
                .frame(height: 4)

            // Content
            Group {
                switch result {
                case .found(let data):
                    foundView(data)
                case .noTranslation(let data):
                    noTranslationView(data)
                case .noArticle:
                    noArticleView()
                case .error(let message):
                    errorView(message)
                }
            }
            .padding(BookTheme.cardPadding)
        }
        .background(BookTheme.surface)
        .cornerRadius(BookTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BookTheme.cornerRadius)
                .stroke(BookTheme.border, lineWidth: 1)
        )
        .shadow(color: BookTheme.cardShadow, radius: BookTheme.cardShadowRadius, y: 1)
    }

    // MARK: - Found Translation

    @ViewBuilder
    private func foundView(_ data: TranslationResult.FoundTranslation) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Badge
            Text("FOUND")
                .font(.system(size: 11, weight: .bold, design: .default))
                .foregroundColor(BookTheme.success)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(BookTheme.successBackground)
                .cornerRadius(20)

            // English title label
            Text("\(data.englishTitle) in \(languageName):")
                .font(BookTheme.bodyFontItalic(size: 14))
                .foregroundColor(BookTheme.textSecondary)

            // Image + translated title row
            HStack(alignment: .top, spacing: 16) {
                if let imageUrl = data.imageUrl {
                    AsyncImage(url: imageUrl) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: BookTheme.thumbnailSize, height: BookTheme.thumbnailSize)
                                .clipped()
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(BookTheme.border, lineWidth: 1)
                                )
                        case .failure:
                            EmptyView()
                        default:
                            RoundedRectangle(cornerRadius: 8)
                                .fill(BookTheme.background)
                                .frame(width: BookTheme.thumbnailSize, height: BookTheme.thumbnailSize)
                                .overlay(
                                    ProgressView()
                                        .tint(BookTheme.primary)
                                )
                        }
                    }
                }

                Text(data.translatedTitle)
                    .font(BookTheme.headingFont(size: 28))
                    .foregroundColor(BookTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Extract
            if !data.extract.isEmpty {
                Text(truncateExtract(data.extract, maxLength: 300))
                    .font(BookTheme.bodyFont(size: 13, weight: .light))
                    .foregroundColor(BookTheme.textSecondary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Links
            VStack(spacing: 8) {
                // Primary: target language Wikipedia
                Link(destination: data.translatedUrl) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.system(size: 14))
                        Text("\(languageName) Wikipedia")
                            .font(BookTheme.bodyFont(size: 14))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .foregroundColor(.white)
                    .background(BookTheme.primary)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(BookTheme.primaryDark, lineWidth: 1)
                    )
                }

                // Secondary: English Wikipedia
                Link(destination: data.englishUrl) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.system(size: 14))
                        Text("English Wikipedia")
                            .font(BookTheme.bodyFont(size: 14))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .foregroundColor(BookTheme.primary)
                    .background(BookTheme.background)
                    .cornerRadius(8)
                }
            }
        }
    }

    // MARK: - No Translation

    @ViewBuilder
    private func noTranslationView(_ data: TranslationResult.NoTranslation) -> some View {
        VStack(spacing: 12) {
            Text("🔍")
                .font(.system(size: 40))
                .opacity(0.6)

            if let imageUrl = data.englishImage {
                AsyncImage(url: imageUrl) { phase in
                    if case .success(let image) = phase {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: BookTheme.thumbnailSize, height: BookTheme.thumbnailSize)
                            .clipped()
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(BookTheme.border, lineWidth: 1)
                            )
                    }
                }
            }

            Text("No \(languageName) page found")
                .font(BookTheme.headingFont(size: 18))
                .foregroundColor(BookTheme.text)

            Text("The English Wikipedia article for **\(data.englishTitle)** exists, but no \(languageName) version is available.")
                .font(BookTheme.bodyFont(size: 14, weight: .light))
                .foregroundColor(BookTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            Link(destination: data.englishUrl) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 14))
                    Text("View English Wikipedia page")
                        .font(BookTheme.bodyFont(size: 14))
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .foregroundColor(BookTheme.primary)
                .background(BookTheme.background)
                .cornerRadius(8)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - No Article

    @ViewBuilder
    private func noArticleView() -> some View {
        VStack(spacing: 12) {
            Text("❓")
                .font(.system(size: 40))
                .opacity(0.6)

            Text("No article found")
                .font(BookTheme.headingFont(size: 18))
                .foregroundColor(BookTheme.text)

            Text("No English Wikipedia article was found for that search term. Try a different spelling or term.")
                .font(BookTheme.bodyFont(size: 14, weight: .light))
                .foregroundColor(BookTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Error

    @ViewBuilder
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text("⚠️")
                .font(.system(size: 40))
                .opacity(0.6)

            Text("Something went wrong")
                .font(BookTheme.headingFont(size: 18))
                .foregroundColor(BookTheme.text)

            Text(message)
                .font(BookTheme.bodyFont(size: 14, weight: .light))
                .foregroundColor(BookTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    private func truncateExtract(_ text: String, maxLength: Int) -> String {
        guard text.count > maxLength else { return text }
        let truncated = String(text.prefix(maxLength))
        if let lastPeriod = truncated.lastIndex(of: "."),
           truncated.distance(from: truncated.startIndex, to: lastPeriod) > maxLength / 2 {
            return String(truncated[...lastPeriod])
        }
        return truncated.trimmingCharacters(in: .whitespaces) + "..."
    }
}
