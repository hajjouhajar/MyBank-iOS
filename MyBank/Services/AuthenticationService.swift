import Foundation

enum AuthError: LocalizedError {
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Identifiant ou mot de passe incorrect. Utilisez les identifiants de démonstration."
        }
    }
}

final class AuthenticationService: AuthenticationServiceProtocol {
    private let keychain: KeychainServiceProtocol
    private let dataStore: MockDataStore

    init(
        keychain: KeychainServiceProtocol = KeychainService(),
        dataStore: MockDataStore = .shared
    ) {
        self.keychain = keychain
        self.dataStore = dataStore
    }

    var isBiometricEnabled: Bool {
        get {
            (try? keychain.read(forKey: AppConstants.keychainBiometricEnabledKey)) == "true"
        }
        set {
            try? keychain.save(newValue ? "true" : "false", forKey: AppConstants.keychainBiometricEnabledKey)
        }
    }

    func login(email: String, password: String) async throws -> User {
        try await Task.sleep(nanoseconds: 500_000_000)

        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedEmail == AppConstants.demoEmail.lowercased(),
              password == AppConstants.demoPassword else {
            throw AuthError.invalidCredentials
        }

        // Store only an opaque demo session token in Keychain, never the raw password.
        let demoToken = "demo_token_\(UUID().uuidString)"
        try keychain.save(demoToken, forKey: AppConstants.keychainSessionTokenKey)

        return await dataStore.demoUser
    }

    func restoreSession() async throws -> User? {
        guard let token = try keychain.read(forKey: AppConstants.keychainSessionTokenKey),
              !token.isEmpty else {
            return nil
        }
        return await dataStore.demoUser
    }

    func logout() throws {
        try keychain.delete(forKey: AppConstants.keychainSessionTokenKey)
    }
}
