import SwiftUI

struct BaseTextField: View {

    @Binding var text: String
    var focusField: FocusState<AppTextField?>.Binding? = nil
    var focusedField: AppTextField? = nil
    var placeholder: String = ""
    var isPassword: Bool = false
    var enabled: Bool = true
    var keyboardType: UIKeyboardType = .default
    var submitLabel: SubmitLabel = .next
    var textInputAutoCapitalization: TextInputAutocapitalization = .sentences
    var onSubmit: () -> Void = {}

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(.appBackground)
                .frame(height: 52)

            if text.isEmpty {
                Text(placeholder)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appPrimary.opacity(0.5))
                    .padding(.horizontal, 20)
                    .allowsHitTesting(false)
            }

            Group {
                if isPassword {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(textInputAutoCapitalization)
                }
            }
            .font(.kadiBodyMedium)
            .foregroundStyle(.appPrimary)
            .tint(.appSecondary)
            .submitLabel(submitLabel)
            .onSubmit { onSubmit() }
            .disabled(!enabled)
            .modifier(
                OptionalTextFieldFocusModifier(
                    focusField: focusField,
                    focusedField: focusedField
                )
            )
            .padding(.horizontal, 20)
        }
        .frame(height: 52)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private struct OptionalTextFieldFocusModifier: ViewModifier {

    let focusField: FocusState<AppTextField?>.Binding?
    let focusedField: AppTextField?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let focusField, let focusedField {
            content.focused(focusField, equals: focusedField)
        } else {
            content
        }
    }
}

//#Preview {
//    BaseTextField(text: .constant(""), placeholder: "Placeholder text")
//}
