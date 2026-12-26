import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    let onLoginSuccess: (User) -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppColors.midnightBlue, AppColors.royalBlue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 8) {
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.white)
                    Text("MyBank")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    Text("Votre banque digitale sécurisée")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }

                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Identifiant ou e-mail")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppColors.textSecondary)
                        TextField("demo@mybank.ma", text: $viewModel.email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(AppColors.softBackground)
                            .cornerRadius(10)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mot de passe")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppColors.textSecondary)
                        SecureField("••••••••", text: $viewModel.password)
                            .padding(12)
                            .background(AppColors.softBackground)
                            .cornerRadius(10)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text(errorMessage)
                                .font(.caption)
                        }
                        .foregroundColor(AppColors.danger)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    PrimaryButton(title: "Se connecter", isLoading: viewModel.isLoading) {
                        Task {
                            if let user = await viewModel.login() {
                                onLoginSuccess(user)
                            }
                        }
                    }

                    if viewModel.canUseBiometrics {
                        Button {
                            Task {
                                if let user = await viewModel.loginWithBiometrics() {
                                    onLoginSuccess(user)
                                }
                            }
                        } label: {
                            Label(viewModel.biometricLabel, systemImage: "faceid")
                                .font(.subheadline.weight(.medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(AppColors.softBackground)
                                .foregroundColor(AppColors.royalBlue)
                                .cornerRadius(12)
                        }
                    }

                    Button("Remplir les identifiants de démonstration") {
                        viewModel.fillDemoCredentials()
                    }
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppColors.royalBlue)
                    .padding(.top, 4)
                }
                .padding(24)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.15), radius: 20, y: 10)
                .padding(.horizontal, 20)

                Spacer()

                Text("Application de démonstration • Données fictives")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}
