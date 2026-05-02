import Foundation

struct User: Codable {
    let userId: String
    let username: String
    let profilePicture: Int

    // MARK: -
    // MARK: - Initializer

    init(userId: String = "", username: String = "", profilePicture: Int = 0) {
        self.userId = userId
        self.username = username
        self.profilePicture =
            (profilePicture == 0) ? Self.initialProfilePicture(for: username) : profilePicture
    }
    
    // MARK: -
    // MARK: - Private functions

    private static func initialProfilePicture(for username: String) -> Int {
        guard let first = username.first else { return 0 }
        guard let scalar = Unicode.Scalar(first.uppercased()) else { return 0 }
        let code = Int(scalar.value)
        return code % 18
    }

}

// MARK: -
// MARK: - Identifiable

extension User: Identifiable {
    var id: String { userId }
}

//MARK: -
//MARK: - Hashable

extension User: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(userId)
    }

    static func == (lhs: User, rhs: User) -> Bool {
        lhs.userId == rhs.userId
    }
}

//MARK: -
//MARK: - Extension

extension User {

    func toFirebaseDict() -> [String: Any] {
        [
            "userId": userId,
            "username": username,
            "profilePicture": profilePicture,
        ]
    }

    init?(dict: [String: Any]) {
        guard let userId = dict["userId"] as? String,
            let username = dict["username"] as? String
        else { return nil }
        let profilePicture =
            dict["profilePicture"] as? Int ?? Self.initialProfilePicture(for: username)
        self.init(
            userId: userId,
            username: username,
            profilePicture: profilePicture
        )
    }
}
