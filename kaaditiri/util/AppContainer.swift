import Factory
import FirebaseAuth
import FirebaseDatabase
import Foundation

extension Container {

    var firebaseAuth: Factory<Auth> {
        Factory(self) { Auth.auth() }.singleton
    }

    var firebaseDatabase: Factory<DatabaseReference> {
        Factory(self) { Database.database().reference() }.singleton
    }

    var authRepository: Factory<any AuthRepository> {
        Factory(self) {
            MainActor.assumeIsolated {
                AuthRepositoryImpl(
                    auth: self.firebaseAuth(),
                    database: self.firebaseDatabase()
                )
            }
        }.singleton
    }

    var gameRepository: Factory<any GameRepository> {
        Factory(self) {
            MainActor.assumeIsolated {
                GameRepositoryImpl(database: self.firebaseDatabase())
            }
        }.singleton
    }

    var settingsRepository: Factory<any SettingsRepository> {
        Factory(self) {
            MainActor.assumeIsolated {
                SettingsRepositoryImpl()
            }
        }.singleton
    }

    var commFactory: Factory<any CommFactory> {
        Factory(self) {
            MainActor.assumeIsolated {
                CommFactoryImpl()
            }
        }.singleton
    }

    var textToSpeechHelper: Factory<TextToSpeechHelper> {
        Factory(self) {
            MainActor.assumeIsolated {
                TextToSpeechHelper()
            }
        }.singleton
    }

    var networkHelper: Factory<NetworkHelper> {
        Factory(self) {
            MainActor.assumeIsolated {
                NetworkHelper()
            }
        }.singleton
    }

    var authViewModel: Factory<AuthViewModel> {
        Factory(self) {
            MainActor.assumeIsolated {
                AuthViewModel(
                    authRepository: self.authRepository(),
                    settingsRepository: self.settingsRepository(),
                    textToSpeechHelper: self.textToSpeechHelper()
                )
            }
        }.singleton
    }

    var mainViewModel: Factory<MainViewModel> {
        Factory(self) {
            MainActor.assumeIsolated {
                MainViewModel(
                    gameRepository: self.gameRepository(),
                    authRepository: self.authRepository(),
                    settingsRepository: self.settingsRepository(),
                    textToSpeechHelper: self.textToSpeechHelper(),
                    networkHelper: self.networkHelper(),
                    commFactory: self.commFactory()
                )
            }
        }.singleton
    }

    var profileViewModel: Factory<ProfileViewModel> {
        Factory(self) {
            MainActor.assumeIsolated {
                ProfileViewModel(
                    authRepository: self.authRepository(),
                    gameRepository: self.gameRepository(),
                    settingsRepository: self.settingsRepository(),
                    textToSpeechHelper: self.textToSpeechHelper()
                )
            }
        }.singleton
    }
}
