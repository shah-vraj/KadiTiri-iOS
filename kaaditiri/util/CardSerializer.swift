import Foundation

enum CardSerializer {

    // MARK: -
    // MARK: - Private variables

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = []
        return e
    }()

    private static let decoder = JSONDecoder()

    // MARK: -
    // MARK: - Public functions

    static func toJson(_ card: Card) -> String {
        guard let data = try? encoder.encode(card),
            let json = String(data: data, encoding: .utf8)
        else { return "{}" }
        return json
    }
    
    static func fromJson(_ json: String) -> Card? {
        guard let data = json.data(using: .utf8) else { return nil }
        return try? decoder.decode(Card.self, from: data)
    }

    static func toJsonList(_ cards: [Card]) -> [String] {
        cards.map { toJson($0) }
    }

    static func fromJsonList(_ jsonList: [String]) -> [Card] {
        jsonList.compactMap { fromJson($0) }
    }
}
