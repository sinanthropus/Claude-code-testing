import SwiftUI

struct SuggestionsListView: View {
    let suggestions: [WikiSuggestion]
    var onSelect: (WikiSuggestion) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(suggestions) { suggestion in
                Button {
                    onSelect(suggestion)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(BookTheme.textSecondary)
                            .font(.system(size: 14))

                        Text(suggestion.title)
                            .font(BookTheme.bodyFont(size: 15))
                            .foregroundColor(BookTheme.text)
                            .lineLimit(1)

                        Spacer()

                        if !suggestion.description.isEmpty {
                            Text(suggestion.description)
                                .font(BookTheme.bodyFont(size: 12))
                                .foregroundColor(BookTheme.textSecondary)
                                .lineLimit(1)
                                .frame(maxWidth: 160, alignment: .trailing)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if suggestion.id != suggestions.last?.id {
                    Divider()
                        .background(BookTheme.border.opacity(0.5))
                        .padding(.leading, 40)
                }
            }
        }
        .background(BookTheme.surface)
        .cornerRadius(BookTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BookTheme.cornerRadius)
                .stroke(BookTheme.border, lineWidth: 1)
        )
        .shadow(color: BookTheme.cardShadow, radius: 6, y: 4)
    }
}
