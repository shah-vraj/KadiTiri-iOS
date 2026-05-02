import Foundation

// MARK: -
// MARK: - Protocol

protocol LocalPreferencesStore {
    func getString(forKey key: PreferenceKey) -> String?
    func setString(_ value: String, forKey key: PreferenceKey)
    func getBool(forKey key: PreferenceKey) -> Bool
    func setBool(_ value: Bool, forKey key: PreferenceKey)
    func remove(forKey key: PreferenceKey)
    func clearAll()
}

// MARK: -
// MARK: - Keys

enum PreferenceKey: String, CaseIterable {
    case userId = "pref_user_id"
    case username = "pref_username"
    case profilePicture = "pref_profile_picture"
    case onboardingComplete = "pref_onboarding_complete"
    case selectedLanguage = "pref_selected_language"
}

// MARK: -
// MARK: - UserDefaults

final class UserDefaultsPreferencesStore: LocalPreferencesStore {
    private let defaults = UserDefaults.standard

    func getString(forKey key: PreferenceKey) -> String? {
        defaults.string(forKey: key.rawValue)
    }

    func setString(_ value: String, forKey key: PreferenceKey) {
        defaults.set(value, forKey: key.rawValue)
    }

    func getBool(forKey key: PreferenceKey) -> Bool {
        defaults.bool(forKey: key.rawValue)
    }

    func setBool(_ value: Bool, forKey key: PreferenceKey) {
        defaults.set(value, forKey: key.rawValue)
    }

    func remove(forKey key: PreferenceKey) {
        defaults.removeObject(forKey: key.rawValue)
    }

    func clearAll() {
        PreferenceKey.allCases.forEach { defaults.removeObject(forKey: $0.rawValue) }
    }
}
