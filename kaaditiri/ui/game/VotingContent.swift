import SwiftUI

struct VotingContent: View {

    let uiState: GameUiState
    let currentUser: User
    let onVote: (String) -> Void

    private var hasVoted: Bool {
        uiState.reshuffleVotes[currentUser.userId] != nil
    }

    private var bidVoterNames: [String] {
        uiState.participants
            .filter { uiState.reshuffleVotes[$0.userId] == MainViewModel.voteBid }
            .map { $0.username }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(AppStrings.votingPhase)
                    .font(.kadiHeadlineMedium)
                    .fontWeight(.bold)
                    .foregroundStyle(.appPrimary)
                
                Text(AppStrings.allPlayersPassed)
                    .font(.kadiBodyLarge)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.appPrimary)
                
                Text(AppStrings.votesCast(uiState.reshuffleVotes.count, uiState.participants.count))
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appPrimary)
                
                if !bidVoterNames.isEmpty {
                    Text(AppStrings.votedToBid(bidVoterNames.joined(separator: ", ")))
                        .font(.kadiBodyMedium)
                        .fontWeight(.semibold)
                        .foregroundStyle(.appSecondary)
                        .multilineTextAlignment(.center)
                }
                
                if !hasVoted {
                    HStack(spacing: 15) {
                        BaseButton(
                            text: AppStrings.reshuffle,
                            backgroundColor: .appPrimary,
                            isLoading: uiState.isProcessing,
                            onButtonClicked: { onVote(MainViewModel.voteReshuffle) }
                        )
                        BaseButton(
                            text: AppStrings.reBid,
                            backgroundColor: .appPrimary,
                            isLoading: uiState.isProcessing,
                            onButtonClicked: { onVote(MainViewModel.voteBid) }
                        )
                    }
                    .padding(.horizontal, 5)
                } else {
                    Text(AppStrings.waitingForOtherVotes)
                        .font(.kadiBodyLarge)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.appPrimary)
                        .padding(.vertical, 16)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(.appBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
