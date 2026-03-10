import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TranslatorViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                headerSection

                // Language selector
                languageSelector

                // Search bar + suggestions
                ZStack(alignment: .top) {
                    VStack(spacing: 0) {
                        SearchBarView(
                            text: $viewModel.searchText,
                            onSubmit: { viewModel.submitSearch() },
                            onClear: { viewModel.clearSearch() }
                        )
                    }

                    // Suggestions overlay
                    if viewModel.showSuggestions && !viewModel.suggestions.isEmpty {
                        SuggestionsListView(
                            suggestions: viewModel.suggestions,
                            onSelect: { suggestion in
                                viewModel.selectSuggestion(suggestion)
                            }
                        )
                        .offset(y: 56)
                        .zIndex(100)
                    }
                }

                // Loading
                if viewModel.isLoading {
                    loadingView
                }

                // Result
                if let result = viewModel.translationResult {
                    TranslationResultView(
                        result: result,
                        languageName: viewModel.selectedLanguage.name
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Spacer(minLength: 40)

                // Footer
                footerSection
            }
            .padding(.horizontal, 16)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(BookTheme.background.ignoresSafeArea())
        .onTapGesture {
            viewModel.hideSuggestions()
        }
        .onChange(of: viewModel.selectedLanguageCode) {
            viewModel.onLanguageChanged()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 6) {
            Text("Wiki Translator")
                .font(BookTheme.headingFont(size: 32))
                .foregroundColor(BookTheme.text)

            Text("Translate proper nouns via Wikipedia")
                .font(BookTheme.bodyFontItalic(size: 14))
                .foregroundColor(BookTheme.textSecondary)
        }
        .padding(.top, 24)
        .padding(.bottom, 8)
    }

    // MARK: - Language Selector

    private var languageSelector: some View {
        HStack(spacing: 12) {
            Text("Translate to:")
                .font(BookTheme.bodyFont(size: 14))
                .foregroundColor(BookTheme.textSecondary)

            Picker("Language", selection: $viewModel.selectedLanguageCode) {
                ForEach(Language.all) { lang in
                    Text(lang.displayName).tag(lang.code)
                }
            }
            .pickerStyle(.menu)
            .tint(BookTheme.text)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BookTheme.surface)
        .cornerRadius(BookTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BookTheme.cornerRadius)
                .stroke(BookTheme.border, lineWidth: 1)
        )
        .shadow(color: BookTheme.cardShadow, radius: BookTheme.cardShadowRadius, y: 1)
    }

    // MARK: - Loading

    private var loadingView: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(BookTheme.primary)
            Text("Looking up translation...")
                .font(BookTheme.bodyFontItalic(size: 14))
                .foregroundColor(BookTheme.textSecondary)
        }
        .padding(.vertical, 20)
    }

    // MARK: - Footer

    private var footerSection: some View {
        HStack(spacing: 4) {
            Text("Powered by the")
                .font(BookTheme.bodyFontItalic(size: 12))
                .foregroundColor(BookTheme.textSecondary)
            Link("Wikipedia API", destination: URL(string: "https://www.mediawiki.org/wiki/API:Main_page")!)
                .font(BookTheme.bodyFontItalic(size: 12))
                .foregroundColor(BookTheme.primary)
        }
        .padding(.bottom, 16)
    }
}

#Preview {
    ContentView()
}
