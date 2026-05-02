import Foundation

struct PlayedCardDto: Codable, Hashable {
    
    // MARK: -
    // MARK: - Public variables
    
    let player: String
    let card: String

    // MARK: -
    // MARK: - Initializer
    
    init(player: String = "", card: String = "") {
        self.player = player
        self.card = card
    }

    // MARK: -
    // MARK: - Public functions
    
    func toPlayedCard() -> (playerId: String, card: Card)? {
        guard let decodedCard = CardSerializer.fromJson(card) else { return nil }
        return (playerId: player, card: decodedCard)
    }
}

//MARK: -
//MARK: - Extension

extension PlayedCardDto {

    // MARK: -
    // MARK: - Initializer

    init?(dict: [String: Any]) {
        guard let player = dict["player"] as? String,
            let card = dict["card"] as? String
        else { return nil }
        self.init(player: player, card: card)
    }

    // MARK: -
    // MARK: - Public functions

    func toFirebaseDict() -> [String: Any] {
        ["player": player, "card": card]
    }
}
