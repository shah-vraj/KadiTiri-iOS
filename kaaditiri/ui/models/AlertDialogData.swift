import Foundation

struct AlertDialogData {
    let title: String
    let message: String
    let subMessage: String
    let confirmButtonText: String
    let cancelButtonText: String
    let onConfirmAction: () -> Void
}
