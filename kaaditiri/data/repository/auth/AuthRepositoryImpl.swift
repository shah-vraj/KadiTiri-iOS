import FirebaseAuth
import FirebaseDatabase
import Foundation

final class AuthRepositoryImpl: AuthRepository {

    // MARK: -
    // MARK: - Private variables

    private let auth: Auth
    private let usersRef: DatabaseReference
    private var userObserverHandles: [String: [DatabaseHandle]] = [:]

    // MARK: -
    // MARK: - Initializer

    init(auth: Auth, database: DatabaseReference) {
        self.auth = auth
        self.usersRef = database.child("users")
    }

    // MARK: -
    // MARK: - Override functions

    func login(email: String, password: String) -> AsyncThrowingStream<User, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let result = try await auth.signIn(
                        withEmail: email,
                        password: password
                    )
                    let uid = result.user.uid
                    let username = result.user.displayName ?? ""
                    continuation.yield(User(userId: uid, username: username))
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    func signup(
        email: String, password: String, username: String
    ) -> AsyncThrowingStream<Void, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let result = try await auth.createUser(
                        withEmail: email,
                        password: password
                    )
                    guard let uid = result.user.uid as String? else {
                        throw NSError(
                            domain: "AuthRepositoryImpl",
                            code: -1,
                            userInfo: [
                                NSLocalizedDescriptionKey:
                                    "User creation failed, UID is null."
                            ]
                        )
                    }
                    let user = User(userId: uid, username: username)
                    try await usersRef.child(uid).setValue(
                        user.toFirebaseDict()
                    )
                    continuation.yield(())
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    func getUserData() -> AsyncThrowingStream<User, Error> {
        AsyncThrowingStream { continuation in
            guard let userId = auth.currentUser?.uid else {
                continuation.finish(
                    throwing: NSError(
                        domain: "AuthRepositoryImpl",
                        code: -2,
                        userInfo: [
                            NSLocalizedDescriptionKey: "User not logged in"
                        ]
                    )
                )
                return
            }

            let handle = usersRef.child(userId).observe(.value) { snapshot in
                if let dict = snapshot.value as? [String: Any],
                    let user = User(dict: dict)
                {
                    continuation.yield(user)
                } else {
                    continuation.finish(
                        throwing: NSError(
                            domain: "AuthRepositoryImpl",
                            code: -3,
                            userInfo: [
                                NSLocalizedDescriptionKey: "User not found"
                            ]
                        )
                    )
                }
            } withCancel: { error in
                continuation.finish(throwing: error)
            }
            userObserverHandles[userId, default: []].append(handle)

            continuation.onTermination = { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.usersRef.child(userId).removeObserver(
                        withHandle: handle
                    )
                    self.userObserverHandles[userId]?.removeAll { $0 == handle }
                }
            }
        }
    }

    func updateUserData(userId: String, user: User) -> AsyncThrowingStream<Void, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    try await usersRef.child(userId).setValue(
                        user.toFirebaseDict()
                    )
                    continuation.yield(())
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    func logout() {
        try? auth.signOut()
    }

    func removeAllListeners(userId: String) {
        userObserverHandles[userId]?.forEach { handle in
            usersRef.child(userId).removeObserver(withHandle: handle)
        }
        userObserverHandles[userId] = nil
    }

    @discardableResult
    func addAuthStateListener(
        _ listener: @escaping (FirebaseAuth.User?) -> Void
    ) -> AuthStateDidChangeListenerHandle {
        auth.addStateDidChangeListener { _, user in listener(user) }
    }

    func removeAuthStateListener(_ handle: AuthStateDidChangeListenerHandle) {
        auth.removeStateDidChangeListener(handle)
    }

    func getCurrentUserEmail() -> String? {
        auth.currentUser?.email
    }

    func sendPasswordResetEmail(email: String) -> AsyncThrowingStream<Void, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    try await auth.sendPasswordReset(withEmail: email)
                    continuation.yield(())
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    func deleteAccount() -> AsyncThrowingStream<Void, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    guard let currentUser = auth.currentUser else {
                        throw NSError(
                            domain: "AuthRepositoryImpl",
                            code: -4,
                            userInfo: [
                                NSLocalizedDescriptionKey: "User not logged in"
                            ]
                        )
                    }

                    let userId = currentUser.uid
                    removeAllListeners(userId: userId)
                    try await usersRef.child(userId).removeValue()
                    try await currentUser.delete()
                    continuation.yield(())
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}
