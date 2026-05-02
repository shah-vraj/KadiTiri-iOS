import Foundation

struct ProfileUiState {
    
    // MARK: -
    // MARK: - Public variables
    
    var username: String = ""
    var email: String = ""
    var selectedImage: Int = 0
    var isLoading: Bool = true

    var selectedImageName: String {
        ProfileUiState.getImageName(for: selectedImage)
    }

    static let availableImages: [String] = (0...17).map { "ic_profile_\($0)" }

    // MARK: -
    // MARK: - Public functions

    static func getImageName(for profilePicture: Int) -> String {
        guard profilePicture >= 0 && profilePicture < availableImages.count else {
            return availableImages[0]
        }
        return availableImages[profilePicture]
    }

}
