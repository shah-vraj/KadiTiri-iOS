import Foundation

enum AlertDialogType {
    case joinRoom(roomCode: String, onJoin: () -> Void)
    case logout(onLogout: () -> Void)
    case forgotPassword(email: String, onForgotPassword: () -> Void)
}
