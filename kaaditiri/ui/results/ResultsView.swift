import SwiftUI

//import Factory

struct ResultsView: View {

    @ObservedObject var viewModel: MainViewModel
    var onPopBackStack: () -> Void

    private var teams: (bidderTeam: TeamDetails, nonBidderTeam: TeamDetails) {
        viewModel.buildTeams(state: viewModel.uiState)
    }

    private var bidderTeamWon: Bool {
        teams.bidderTeam.score >= viewModel.uiState.currentBid
    }

    private var winningTeamName: String {
        bidderTeamWon ? AppStrings.teamBidder : AppStrings.teamNonBidder
    }

    private var currentUserWon: Bool {
        let isOnBidderTeam = teams.bidderTeam.players.contains {
            $0.user.userId == viewModel.user.userId
        }
        return isOnBidderTeam == bidderTeamWon
    }

    var body: some View {
        ZStack {
            Color.appPrimary.ignoresSafeArea()

            VStack(alignment: .center, spacing: 0) {
                Spacer().frame(height: 32)

                Text(AppStrings.gameOver)
                    .font(.kadiTitleLarge)
                    .fontWeight(.bold)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.teamWon(winningTeamName))
                    .font(.kadiTitleMedium)
                    .fontWeight(.bold)
                    .foregroundStyle(.appSecondary)

                Text(AppStrings.bidTarget(viewModel.uiState.currentBid))
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)

                Spacer().frame(height: 16)

                ScrollView {
                    VStack(spacing: 12) {
                        TeamSection(team: teams.bidderTeam, isWinningTeam: bidderTeamWon)
                        TeamSection(team: teams.nonBidderTeam, isWinningTeam: !bidderTeamWon)
                    }
                }
                .frame(maxWidth: .infinity)

                Spacer().frame(height: 12)

                BaseButton(text: AppStrings.leaveRoom) {
                    viewModel.exitGame()
                    onPopBackStack()
                }
                .padding(.horizontal, 16)

                Spacer().frame(height: 16)
            }
            .padding(.horizontal, 16)

            if currentUserWon {
                ConfettiOverlay()
                    .allowsHitTesting(false)
            } else {
                PoopOverlay()
                    .allowsHitTesting(false)
            }
        }
    }
}

private struct ConfettiOverlay: View {

    private let particles = (0..<80).map { _ in ConfettiParticle() }
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(startDate)
            let progress = Float(min(max(elapsed / 5.0, 0), 1))
            let alpha = overlayAlpha(for: elapsed)

            Canvas { context, size in
                let w = Float(size.width)
                let h = Float(size.height)

                for p in particles {
                    let yPos =
                        (p.initialY + progress * p.speed * 1.5 + progress * progress * 0.5) * h
                    let xPos =
                        p.x * w + Float(sin(Double(progress * p.wobbleFrequency * 100)))
                        * p.wobbleAmplitude
                    let rotation = Double(progress * p.rotationSpeed * 360)

                    if yPos > h || yPos < -50 { continue }

                    let center = CGPoint(x: CGFloat(xPos), y: CGFloat(yPos))

                    context.drawLayer { ctx in
                        ctx.translateBy(x: center.x, y: center.y)
                        ctx.rotate(by: .degrees(rotation))

                        if p.isCircle {
                            let r = CGFloat(p.size / 2)
                            let rect = CGRect(
                                x: -r, y: -r, width: r * 2, height: r * 2)
                            ctx.fill(Path(ellipseIn: rect), with: .color(p.color))
                        } else {
                            let rect = CGRect(
                                x: CGFloat(-p.size / 2),
                                y: CGFloat(-p.size / 4),
                                width: CGFloat(p.size),
                                height: CGFloat(p.size / 2)
                            )
                            ctx.fill(Path(rect), with: .color(p.color))
                        }
                    }
                }
            }
            .opacity(alpha)
        }
        .ignoresSafeArea()
        .onAppear { startDate = Date() }
    }

    private func overlayAlpha(for elapsed: TimeInterval) -> Double {
        if elapsed <= 4.3 { return 1 }
        return max(0, 1 - ((elapsed - 4.3) / 0.7))
    }
}

private struct PoopOverlay: View {

    private let particles = (0..<40).map { _ in PoopParticle() }
    @State private var startDate = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(startDate)
            let progress = Float(min(max(elapsed / 5.0, 0), 1))
            let alpha = overlayAlpha(for: elapsed)

            GeometryReader { geo in
                let w = Float(geo.size.width)
                let h = Float(geo.size.height)

                ForEach(0..<particles.count, id: \.self) { i in
                    let p = particles[i]
                    let yOffset =
                        (p.initialY + progress * p.speed * 1.4 + progress * progress * 0.4) * h
                    let xOffset = p.x * w

                    if yOffset <= Float(geo.size.height) && yOffset >= -40 {
                        Text("💩")
                            .font(.system(size: 20))
                            .rotationEffect(.degrees(Double(p.rotationAngle)))
                            .position(x: CGFloat(xOffset), y: CGFloat(yOffset))
                    }
                }
            }
            .opacity(alpha)
        }
        .ignoresSafeArea()
        .onAppear { startDate = Date() }
    }

    private func overlayAlpha(for elapsed: TimeInterval) -> Double {
        if elapsed <= 4.3 { return 1 }
        return max(0, 1 - ((elapsed - 4.3) / 0.7))
    }
}

struct TeamSection: View {

    let team: TeamDetails
    let isWinningTeam: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(team.name)
                        .font(.kadiTitleMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(.appOnPrimary)

                    Spacer()

                    Text(AppStrings.playerPts(team.score))
                        .font(.kadiTitleMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(isWinningTeam ? .appSecondary : .appOnPrimary)
                }

                Spacer().frame(height: 8)

                let sorted = team.players.sorted { $0.score > $1.score }
                ForEach(Array(sorted.enumerated()), id: \.offset) { index, player in
                    PlayerRow(name: player.user.username, score: player.score)

                    if index < sorted.count - 1 {
                        Divider()
                            .background(.appOnPrimary.opacity(0.1))
                            .padding(.vertical, 4)
                    }
                }
            }
            .padding(12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            isWinningTeam
                ? .appSecondary.opacity(0.15)
                : .appOnBackground.opacity(0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct PlayerRow: View {
    let name: String
    let score: Int

    var body: some View {
        HStack {
            Text(name)
                .font(.kadiBodyMedium)
                .foregroundStyle(.appOnPrimary)

            Spacer()

            Text(AppStrings.playerPts(score))
                .font(.kadiBodyMedium)
                .fontWeight(.bold)
                .foregroundStyle(.appOnPrimary)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
    }
}

//#Preview {
//    ResultsView(viewModel: Container.shared.mainViewModel(), onPopBackStack: {})
//}
