import Foundation

struct FriendCard: Hashable {
    let suit: Suit
    let rank: Rank
    let instance: Int

    var description: String {
        "\(suit.symbol)\(rank.shortName) (\(instance.toOrdinal()))"
    }
}

//MARK: -
//MARK: - Extension

extension Int {
    func toOrdinal() -> String {
        let suffix: String
        let mod100 = self % 100
        let mod10  = self % 10
        if mod100 >= 11 && mod100 <= 13 {
            suffix = "th"
        } else {
            switch mod10 {
            case 1:  suffix = "st"
            case 2:  suffix = "nd"
            case 3:  suffix = "rd"
            default: suffix = "th"
            }
        }
        return "\(self)\(suffix)"
    }
}
