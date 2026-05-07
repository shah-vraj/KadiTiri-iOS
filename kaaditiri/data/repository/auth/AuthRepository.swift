import FirebaseAuth
import Foundation

protocol AuthRepository: AnyObject {

    func login(email: String, password: String) -> AsyncThrowingStream<
        User, Error
    >

    func signup(email: String, password: String, username: String)
        -> AsyncThrowingStream<Void, Error>

    func getUserData() -> AsyncThrowingStream<User, Error>

    func updateUserData(userId: String, user: User) -> AsyncThrowingStream<
        Void, Error
    >

    func logout()

    func removeAllListeners(userId: String)

    @discardableResult
    func addAuthStateListener(
        _ listener: @escaping (FirebaseAuth.User?) -> Void
    ) -> AuthStateDidChangeListenerHandle

    func removeAuthStateListener(_ handle: AuthStateDidChangeListenerHandle)

    func getCurrentUserEmail() -> String?

    func sendPasswordResetEmail(email: String) -> AsyncThrowingStream<
        Void, Error
    >

    func deleteAccount() -> AsyncThrowingStream<Void, Error>
}
