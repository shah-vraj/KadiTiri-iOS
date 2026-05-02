import SwiftUI

struct PlayingCardView: View {
    let card: Card
    var onClick: (Card) -> Void = { _ in }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)

            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(uiColor: .lightGray), lineWidth: 1)

            ZStack(alignment: .center) {
                VStack(alignment: .center, spacing: 0) {
                    Text(card.rank.shortName)
                        .font(.kadiTitleMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(card.suit.color)

                    Text(card.suit.symbol)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(card.suit.color)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                Text(card.suit.symbol)
                    .font(.system(size: 48))
                    .foregroundStyle(card.suit.color)

                VStack(alignment: .center, spacing: 0) {
                    Text(card.rank.shortName)
                        .font(.kadiTitleMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(card.suit.color)

                    Text(card.suit.symbol)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(card.suit.color)
                }
                .rotationEffect(.degrees(180))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
            .padding(6)
        }
        .frame(width: 90, height: 130)
        .onTapGesture { onClick(card) }
    }
}

struct DummyCard: View {

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.2))

            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)

            Text(AppStrings.questionMark)
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.8))
        }
        .frame(width: 90, height: 130)
    }
}

#Preview {
    PlayingCardView(card: Card(suit: .spades, rank: .three))
}
