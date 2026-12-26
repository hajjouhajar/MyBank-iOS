import SwiftUI

struct ProfileView: View {
    let user: User
    @StateObject private var viewModel = ProfileViewModel()
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        NavigationStack {
            List {
                Section("Informations personnelles") {
                    LabeledContent("Nom complet", value: user.fullName)
                    LabeledContent("E-mail", value: user.email)
                    LabeledContent("Téléphone", value: user.phoneNumber)
                    LabeledContent("N° Client", value: user.customerNumber)
                    LabeledContent("Offre", value: user.tier)
                }

                Section("Sécurité") {
                    if viewModel.canUseBiometrics {
                        Toggle(viewModel.biometricTitle, isOn: Binding(
                            get: { viewModel.isBiometricEnabled },
                            set: { viewModel.toggleBiometrics($0) }
                        ))
                        .tint(AppColors.royalBlue)
                    } else {
                        Text("Authentification biométrique non disponible sur cet appareil.")
                            .font(.caption)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        coordinator.logout()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Se déconnecter")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profil & Paramètres")
        }
    }
}
