import Foundation

enum AlertDialogType {
    case joinRoom(roomCode: String, onJoin: () -> Void)
    case logout(onLogout: () -> Void)
    case forgotPassword(email: String, onForgotPassword: () -> Void)
    case deleteAccount(email: String, onDelete: () -> Void)
    case updateAvailable(version: String, onUpdate: () -> Void)
}
