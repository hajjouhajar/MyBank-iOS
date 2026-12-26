import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var isBiometricEnabled: Bool
    @Published var errorMessage: String?

    private var authService: AuthenticationServiceProtocol
    private let biometricService: BiometricServiceProtocol

    init(
        authService: AuthenticationServiceProtocol = AuthenticationService(),
        biometricService: BiometricServiceProtocol = BiometricService()
    ) {
        self.authService = authService
        self.biometricService = biometricService
        self.isBiometricEnabled = authService.isBiometricEnabled
    }

    var biometricTitle: String {
        "Connexion par \(biometricService.biometricTypeName())"
    }

    var canUseBiometrics: Bool {
        biometricService.canEvaluateBiometrics()
    }

    func toggleBiometrics(_ enabled: Bool) {
        authService.isBiometricEnabled = enabled
        isBiometricEnabled = enabled
    }
}
