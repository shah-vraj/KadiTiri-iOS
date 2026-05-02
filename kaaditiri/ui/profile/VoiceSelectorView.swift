import SwiftUI

struct VoiceSelectorView: View {

    var voices: [VoiceInfo]
    var selectedVoiceName: String
    var enabled: Bool = true
    var onVoiceSelected: (VoiceInfo, Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AppStrings.selectCharacterVoice)
                .font(.kadiLabelLarge)
                .foregroundStyle(.appOnPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(voices.enumerated()), id: \.offset) { index, voice in
                        let isSelected = selectedVoiceName == voice.name
                        Text(AppStrings.voiceType(index + 1))
                            .font(.kadiLabelMedium)
                            .foregroundStyle(.appOnPrimary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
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
                            .onTapGesture {
                                guard enabled else { return }
                                onVoiceSelected(voice, true)
                            }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            if selectedVoiceName.trimmingCharacters(in: .whitespaces).isEmpty,
                let first = voices.first
            {
                onVoiceSelected(first, false)
            }
        }
    }
}
