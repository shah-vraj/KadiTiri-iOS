import SwiftUI

struct ImagePickerDialog: View {

    var onImageSelected: (Int) -> Void
    var onDismiss: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 80), spacing: 12)]

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(alignment: .leading, spacing: 16) {
                Text(AppStrings.selectAnImage)
                    .font(.kadiTitleLarge)
                    .foregroundStyle(.appOnPrimary)

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 25) {
                        ForEach(0..<ProfileUiState.availableImages.count, id: \.self) { index in
                            Image(ProfileUiState.availableImages[index])
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                                .onTapGesture { onImageSelected(index) }
                        }
                    }
                }
                .frame(maxHeight: 300)

                HStack {
                    Spacer()
                    Text(AppStrings.cancel)
                        .font(.kadiLabelMedium)
                        .foregroundStyle(.appOnPrimary)
                        .padding(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(.appOnPrimary, lineWidth: 1)
                        )
                        .onTapGesture { onDismiss() }
                }
            }
            .padding(16)
            .background(.blackSuit)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 24)
        }
    }
}
