import SwiftUI

struct LanguageSelectorView: View {

    var selectedLanguage: String
    var enabled: Bool = true
    var onLanguageSelected: (String) -> Void

    private let languages: [(code: String, label: String)] = [
        ("en", "English (US)"),
        ("en-GB", "English (UK)"),
        ("gu", "ગુજરાતી"),
        ("hi", "हिन्दी"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AppStrings.language)
                .font(.kadiLabelLarge)
                .foregroundStyle(.appOnPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(languages, id: \.code) { lang in
                        let isSelected = selectedLanguage == lang.code
                        Text(lang.label)
                            .font(.kadiLabelMedium)
                            .foregroundStyle(.appOnPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                isSelected
                                    ? .appOnPrimary.opacity(0.2)
                                    : Color.clear
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        isSelected
                                            ? .appOnPrimary
                                            : .appOnPrimary.opacity(0.3),
                                        lineWidth: 1
                                    )
                            )
                            .padding(1)
                            .onTapGesture {
                                guard enabled else { return }
                                onLanguageSelected(lang.code)
                            }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
