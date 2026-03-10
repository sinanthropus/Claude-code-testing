import SwiftUI
import Combine

@MainActor
class TranslatorViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var suggestions: [WikiSuggestion] = []
    @Published var showSuggestions: Bool = false
    @Published var translationResult: TranslationResult?
    @Published var isLoading: Bool = false
    @AppStorage("selectedLanguage") var selectedLanguageCode: String = "tr"

    private var searchTask: Task<Void, Never>?
    private var translationTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()
    private var suppressNextSearch: Bool = false
    private(set) var lastSearchedTitle: String?

    var selectedLanguage: Language {
        Language.all.first { $0.code == selectedLanguageCode } ?? Language.all[0]
    }

    init() {
        // Debounced search for suggestions
        $searchText
            .debounce(for: .milliseconds(250), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.fetchSuggestionsIfNeeded(query: query)
            }
            .store(in: &cancellables)
    }

    private func fetchSuggestionsIfNeeded(query: String) {
        if suppressNextSearch {
            suppressNextSearch = false
            return
        }

        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 2 else {
            suggestions = []
            showSuggestions = false
            return
        }

        searchTask?.cancel()
        searchTask = Task {
            do {
                let results = try await WikipediaService.shared.fetchSuggestions(query: trimmed)
                guard !Task.isCancelled else { return }
                self.suggestions = results
                self.showSuggestions = !results.isEmpty
            } catch {
                if !Task.isCancelled {
                    self.suggestions = []
                    self.showSuggestions = false
                }
            }
        }
    }

    func selectSuggestion(_ suggestion: WikiSuggestion) {
        suppressNextSearch = true
        searchTask?.cancel()
        suggestions = []
        showSuggestions = false
        searchText = suggestion.title
        performTranslation(title: suggestion.title)
    }

    func submitSearch() {
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        suppressNextSearch = true
        searchTask?.cancel()
        suggestions = []
        showSuggestions = false
        performTranslation(title: trimmed)
    }

    func onLanguageChanged() {
        guard let title = lastSearchedTitle, !title.isEmpty else { return }
        performTranslation(title: title)
    }

    func performTranslation(title: String) {
        lastSearchedTitle = title
        translationTask?.cancel()
        isLoading = true
        translationResult = nil

        translationTask = Task {
            do {
                let result = try await WikipediaService.shared.fetchTranslation(
                    title: title,
                    targetLang: selectedLanguageCode
                )
                guard !Task.isCancelled else { return }
                self.translationResult = result
                self.isLoading = false
            } catch {
                guard !Task.isCancelled else { return }
                self.translationResult = .error("Could not reach Wikipedia. Check your connection and try again.")
                self.isLoading = false
            }
        }
    }

    func clearSearch() {
        searchText = ""
        suggestions = []
        showSuggestions = false
        translationResult = nil
        isLoading = false
        searchTask?.cancel()
        translationTask?.cancel()
    }

    func hideSuggestions() {
        showSuggestions = false
    }
}
