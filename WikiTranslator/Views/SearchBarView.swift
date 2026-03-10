import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    var onSubmit: () -> Void
    var onClear: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(BookTheme.textSecondary)
                .font(.system(size: 18))

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text("Search English Wikipedia...")
                        .font(BookTheme.bodyFontItalic(size: 16))
                        .foregroundColor(BookTheme.placeholder)
                }
                TextField("", text: $text)
                    .font(BookTheme.bodyFont(size: 16))
                    .foregroundColor(BookTheme.text)
                    .focused($isFocused)
                    .submitLabel(.search)
                    .onSubmit {
                        onSubmit()
                    }
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }

            if !text.isEmpty {
                Button(action: onClear) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(BookTheme.textSecondary)
                        .font(.system(size: 18))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(BookTheme.surface)
        .cornerRadius(BookTheme.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BookTheme.cornerRadius)
                .stroke(isFocused ? BookTheme.primary : BookTheme.border, lineWidth: 1)
        )
        .shadow(color: BookTheme.cardShadow, radius: BookTheme.cardShadowRadius, y: 1)
    }
}
