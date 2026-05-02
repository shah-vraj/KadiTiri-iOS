import Foundation

struct Communication: Codable, Hashable {
    let senderId: String
    let message: String
    let voiceLanguage: String
    let voiceName: String
    let languageCode: String
    let countryCode: String

    init(
        senderId: String = "",
        message: String = "",
        voiceLanguage: String = "",
        voiceName: String = "",
        languageCode: String = "",
        countryCode: String = ""
    ) {
        self.senderId = senderId
        self.message = message
        self.voiceLanguage = voiceLanguage
        self.voiceName = voiceName
        self.languageCode = languageCode
        self.countryCode = countryCode
    }
}

//MARK: -
//MARK: - Extension

extension Communication {

    // MARK: -
    // MARK: - Initializer

    init?(dict: [String: Any]) {
        self.init(
            senderId: dict["senderId"] as? String ?? "",
            message: dict["message"] as? String ?? "",
            voiceLanguage: dict["voiceLanguage"] as? String ?? "",
            voiceName: dict["voiceName"] as? String ?? "",
            languageCode: dict["languageCode"] as? String ?? "",
            countryCode: dict["countryCode"] as? String ?? ""
        )
    }

    // MARK: -
    // MARK: - Public functions

    func toFirebaseDict() -> [String: Any] {
        [
            "senderId": senderId,
            "message": message,
            "voiceLanguage": voiceLanguage,
            "voiceName": voiceName,
            "languageCode": languageCode,
            "countryCode": countryCode,
        ]
    }
}
