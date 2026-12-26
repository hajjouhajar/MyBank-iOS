import Foundation
import LocalAuthentication

enum BiometricError: LocalizedError {
    case notAvailable
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "L'authentification biométrique n'est pas disponible sur cet appareil."
        case .failed(let message):
            return message
        }
    }
}

final class BiometricService: BiometricServiceProtocol {
    func canEvaluateBiometrics() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    func biometricTypeName() -> String {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        switch context.biometryType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        default:
            return "Biométrie"
        }
    }

    func authenticate(reason: String) async throws -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Annuler"
        var authError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authError) else {
            throw BiometricError.notAvailable
        }

        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
                if success {
                    continuation.resume(returning: true)
                } else {
                    let message = error?.localizedDescription ?? "Authentification biométrique annulée."
                    continuation.resume(throwing: BiometricError.failed(message))
                }
            }
        }
    }
}
