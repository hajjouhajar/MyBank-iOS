import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

enum APIError: LocalizedError, Equatable {
    case invalidURL
    case networkError(String)
    case httpError(statusCode: Int)
    case decodingError
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "L'URL de la requête est invalide."
        case .networkError(let message):
            return "Erreur réseau : \(message)"
        case .httpError(let statusCode):
            return "Erreur serveur (code \(statusCode))."
        case .decodingError:
            return "Impossible de lire la réponse du serveur."
        case .unauthorized:
            return "Session expirée ou non autorisée."
        }
    }
}

protocol APIServiceProtocol {
    func request<T: Decodable>(
        endpoint: String,
        method: HTTPMethod,
        body: Encodable?
    ) async throws -> T
}

protocol KeychainServiceProtocol {
    func save(_ value: String, forKey key: String) throws
    func read(forKey key: String) throws -> String?
    func delete(forKey key: String) throws
}

protocol BiometricServiceProtocol {
    func canEvaluateBiometrics() -> Bool
    func biometricTypeName() -> String
    func authenticate(reason: String) async throws -> Bool
}

protocol AuthenticationServiceProtocol {
    func login(email: String, password: String) async throws -> User
    func restoreSession() async throws -> User?
    func logout() throws
    var isBiometricEnabled: Bool { get set }
}

protocol AccountServiceProtocol {
    func fetchAccounts() async throws -> [BankAccount]
    func fetchAccount(by id: UUID) async throws -> BankAccount
}

protocol TransactionServiceProtocol {
    func fetchTransactions(accountId: UUID?) async throws -> [Transaction]
}

protocol TransferServiceProtocol {
    func executeTransfer(_ request: TransferRequest) async throws -> TransferReceipt
    func fetchSavedBeneficiaries() async throws -> [Beneficiary]
}
