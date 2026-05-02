import Foundation

struct AlertDialogData {
    let title: String
    let message: String
    let subMessage: String
    let onConfirmAction: () -> Void
}
