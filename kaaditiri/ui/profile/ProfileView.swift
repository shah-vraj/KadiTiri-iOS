import SwiftUI

struct ProfileView: View {

    @ObservedObject var viewModel: ProfileViewModel
    var onLogout: () -> Void
    var onHowToPlayClick: () -> Void

    @State private var isShowingForgotPasswordDialog = false

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            ScrollView {
                LazyVStack(spacing: 16) {
                    ZStack(alignment: .bottomTrailing) {
                        Image(viewModel.uiState.selectedImageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .padding(15)
                            .clipShape(Circle())
                            .background(Color.appOnPrimary.opacity(0.9).clipShape(Circle()))
                            .onTapGesture {
                                guard !viewModel.uiState.isLoading else { return }
                                viewModel.onImagePickerShown(true)
                            }

                        Image(systemName: "pencil")
                            .foregroundStyle(.appPrimary)
                            .padding(8)
                            .background(.appOnPrimary)
                            .clipShape(Circle())
                            .offset(y: 5)
                            .allowsHitTesting(false)
                    }

                    BaseTextField(
                        text: Binding(
                            get: { viewModel.uiState.username },
                            set: { viewModel.onUsernameChange($0) }
                        ),
                        placeholder: AppStrings.usernameField
                    )
                    .padding(.top, 16)
                    .disabled(viewModel.uiState.isLoading)

                    BaseTextField(
                        text: .constant(viewModel.uiState.email),
                        placeholder: AppStrings.emailField,
                        enabled: false
                    )
                    .disabled(true)

                    Text(AppStrings.resetPassword)
                        .font(.kadiLabelMedium)
                        .foregroundStyle(.appOnPrimary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.top, 10)
                        .onTapGesture {
                            guard !viewModel.uiState.isLoading else { return }
                            isShowingForgotPasswordDialog = true
                        }

                    if viewModel.hasUserDataChanged {
                        BaseButton(
                            text: AppStrings.save,
                            enabled: !viewModel.uiState.isLoading,
                            isLoading: viewModel.uiState.isLoading,
                            onButtonClicked: { viewModel.saveProfile() }
                        )
                    }

                    // Need to figure out common voice comm strategy for android and ios
//                    HStack {
//                        Text(AppStrings.voiceComms)
//                            .font(.kadiLabelLarge)
//                            .foregroundStyle(.appOnPrimary)
//
//                        Spacer()
//
//                        Toggle(
//                            "",
//                            isOn: Binding(
//                                get: { viewModel.hasVoiceCommsEnabled },
//                                set: { viewModel.setVoiceCommsEnabled($0) }
//                            )
//                        )
//                        .toggleStyle(OldToggleStyle())
//                        .tint(.appOnPrimary)
//                        .labelsHidden()
//                        .disabled(viewModel.uiState.isLoading)
//                    }
//                    .frame(maxWidth: .infinity)
//
//                    VStack(spacing: 8) {
//                        if viewModel.hasVoiceCommsEnabled {
                            LanguageSelectorView(
                                selectedLanguage: viewModel.voiceLanguage,
                                enabled: !viewModel.uiState.isLoading,
                                onLanguageSelected: { viewModel.setVoiceLanguage($0) }
                            )
                            .transition(.opacity)
//                        }

//                        if viewModel.hasVoiceCommsEnabled && !viewModel.availableVoices.isEmpty {
//                            VoiceSelectorView(
//                                voices: viewModel.availableVoices,
//                                selectedVoiceName: viewModel.voiceName,
//                                enabled: !viewModel.uiState.isLoading,
//                                onVoiceSelected: { voice, playTest in
//                                    if playTest {
//                                        viewModel.setVoiceAndPlayTestMessage(
//                                            voice: voice,
//                                            message: AppStrings.testVoiceMessage
//                                        )
//                                    } else {
//                                        viewModel.setVoice(voice)
//                                    }
//                                }
//                            )
//                            .transition(.opacity)
//                        }
//                    }
//                    .animation(.easeInOut(duration: 0.1), value: viewModel.hasVoiceCommsEnabled)
//                    .animation(.easeInOut(duration: 0.1), value: viewModel.availableVoices.count)
                    .padding(.bottom, 16)

                    VStack(spacing: 16) {
                        OnPrimarySolidButton(
                            text: AppStrings.howToPlay,
                            enabled: !viewModel.uiState.isLoading,
                            onButtonClicked: {
                                guard !viewModel.uiState.isLoading else { return }
                                onHowToPlayClick()
                            }
                        )

                        OnPrimaryStrokeButton(
                            text: AppStrings.logout,
                            enabled: !viewModel.uiState.isLoading,
                            onButtonClicked: {
                                guard !viewModel.uiState.isLoading else { return }
                                viewModel.showAlertDialog(
                                    AlertDialogData.make(
                                        for: .logout(onLogout: {
                                            viewModel.showAlertDialog(nil)
                                            viewModel.logout()
                                            onLogout()
                                        }))
                                )
                            }
                        )

                        OnPrimaryStrokeButton(
                            text: AppStrings.deleteAccount,
                            enabled: !viewModel.uiState.isLoading,
                            onButtonClicked: {
                                guard !viewModel.uiState.isLoading else { return }
                                viewModel.showAlertDialog(
                                    AlertDialogData.make(
                                        for: .deleteAccount(
                                            email: viewModel.uiState.email,
                                            onDelete: {
                                                viewModel.showAlertDialog(nil)
                                                viewModel.deleteAccount(onSuccess: onLogout)
                                            }
                                        ))
                                )
                            }
                        )
                    }
                }
            }
            .padding(16)
            .scrollBounceBehavior(.basedOnSize)

            if viewModel.uiState.isLoading && !viewModel.hasUserDataChanged {
                Color.black.opacity(0.5).ignoresSafeArea()
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.appOnPrimary)
                    .scaleEffect(1.5)
            }

            if viewModel.isImagePickerShown {
                ImagePickerDialog(
                    onImageSelected: { index in
                        viewModel.onUserImageChange(index)
                        viewModel.onImagePickerShown(false)
                    },
                    onDismiss: { viewModel.onImagePickerShown(false) }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
                .zIndex(1000)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isImagePickerShown)
        .handleToast(viewModel: viewModel)
        .handleAlertDialog(viewModel: viewModel)
        .onAppear { viewModel.loadCurrentUser() }
        .onChange(of: viewModel.voiceLanguage) { _, _ in
            viewModel.loadAvailableVoices()
        }
        .onChange(of: isShowingForgotPasswordDialog) { _, showing in
            guard showing else { return }
            viewModel.showAlertDialog(
                AlertDialogData.make(
                    for: .forgotPassword(
                        email: viewModel.uiState.email,
                        onForgotPassword: {
                            viewModel.showAlertDialog(nil)
                            viewModel.sendPasswordReset()
                        }
                    ))
            )
            isShowingForgotPasswordDialog = false
        }
        .keyboardDismissToolbar()
        .dismissKeyboardOnTap()
    }
}

// MARK: -
// MARK: - OldToggleStyle

struct OldToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label

            Spacer()
            
            RoundedRectangle(cornerRadius: 16)
                .fill(.appOnPrimary)
                .frame(width: 50, height: 30)
                .overlay(
                    Circle()
                        .fill(.appPrimary)
                        .padding(3)
                        .offset(x: configuration.isOn ? 10 : -10) // Smooth movement
                )
                .onTapGesture {
                    withAnimation(.spring()) {
                        configuration.isOn.toggle()
                    }
                }
        }
    }
}

//#Preview {
//    ProfileView(viewModel: Container.shared.profileViewModel(), onLogout: {}, onHowToPlayClick: {})
//}
