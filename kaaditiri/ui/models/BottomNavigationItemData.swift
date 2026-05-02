import SwiftUI

struct BottomNavigationItemData {
    let type: HomeScreenType
    let image: BottomNavImage
    let text: String
    let onClick: () -> Void

    enum BottomNavImage {
        case systemImage(String)
        case customImage(String)
    }
}

// MARK: -
// MARK: - HomeScreenType

enum HomeScreenType: String, CaseIterable {
    case availableRooms
    case history
    case profile
}
