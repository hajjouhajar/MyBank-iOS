import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let authService: AuthenticationServiceProtocol
    private let biometricService: BiometricServiceProtocol

    init(
        authService: AuthenticationServiceProtocol = AuthenticationService(),
        biometricService: BiometricServiceProtocol = BiometricService()
    ) {
        self.authService = authService
        self.biometricService = biometricService
    }

    var canUseBiometrics: Bool {
        authService.isBiometricEnabled && biometricService.canEvaluateBiometrics()
    }

    var biometricLabel: String {
        "Se connecter avec \(biometricService.biometricTypeName())"
    }

    func fillDemoCredentials() {
        email = AppConstants.demoEmail
        password = AppConstants.demoPassword
        errorMessage = nil
    }

    func login() async -> User? {
        errorMessage = nil
        do {
            try Validators.validateEmail(email)
            try Validators.validatePassword(password)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }

        isLoading = true
        defer { isLoading = false }

        do {
            return try await authService.login(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func loginWithBiometrics() async -> User? {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            let authenticated = try await biometricService.authenticate(
                reason: "Accéder à votre espace MyBank"
            )
            guard authenticated else { return nil }
            if let restored = try await authService.restoreSession() {
                return restored
            }
            return try await authService.login(
                email: AppConstants.demoEmail,
                password: AppConstants.demoPassword
            )
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
}
