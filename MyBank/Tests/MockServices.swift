import Foundation
@testable import MyBank

final class MockAuthService: AuthenticationServiceProtocol {
    var isBiometricEnabled: Bool = false
    var shouldFailLogin: Bool = false
    var stubbedUser = User(
        id: UUID(),
        fullName: "Test User",
        email: "demo@mybank.ma",
        phoneNumber: "+212 6 00 00 00 00",
        customerNumber: "MB-0001",
        tier: "Premier"
    )

    func login(email: String, password: String) async throws -> User {
        if shouldFailLogin {
            throw AuthError.invalidCredentials
        }
        return stubbedUser
    }

    func restoreSession() async throws -> User? {
        return nil
    }

    func logout() throws {}
}

final class MockBiometricService: BiometricServiceProtocol {
    var canEvaluate: Bool = true
    var shouldSucceed: Bool = true

    func canEvaluateBiometrics() -> Bool { canEvaluate }
    func biometricTypeName() -> String { "Face ID" }
    func authenticate(reason: String) async throws -> Bool {
        if !shouldSucceed {
            throw BiometricError.failed("Échec biométrique")
        }
        return true
    }
}

final class MockAccountService: AccountServiceProtocol {
    var shouldFail: Bool = false
    var accounts: [BankAccount] = [
        BankAccount(
            id: UUID(),
            name: "Compte Courant",
            type: .checking,
            accountNumber: "007810000451290001234567",
            iban: "MA64007810000451290001234567",
            balance: 10_000.0,
            currency: "MAD",
            cardLastFour: "1234",
            cardExpiry: "12/28"
        )
    ]

    func fetchAccounts() async throws -> [BankAccount] {
        if shouldFail {
            throw APIError.networkError("Hors ligne")
        }
        return accounts
    }

    func fetchAccount(by id: UUID) async throws -> BankAccount {
        guard let account = accounts.first(where: { $0.id == id }) else {
            throw APIError.httpError(statusCode: 404)
        }
        return account
    }
}

final class MockTransactionService: TransactionServiceProtocol {
    var shouldFail: Bool = false
    var transactions: [Transaction] = []

    func fetchTransactions(accountId: UUID?) async throws -> [Transaction] {
        if shouldFail {
            throw APIError.httpError(statusCode: 500)
        }
        if let accountId {
            return transactions.filter { $0.accountId == accountId }
        }
        return transactions
    }
}

final class MockTransferService: TransferServiceProtocol {
    var shouldFail: Bool = false
    var accountService: MockAccountService?

    func executeTransfer(_ request: TransferRequest) async throws -> TransferReceipt {
        if shouldFail {
            throw APIError.httpError(statusCode: 500)
        }
        if let accountService,
           let index = accountService.accounts.firstIndex(where: { $0.id == request.sourceAccountId }) {
            accountService.accounts[index].balance -= request.amount
        }
        return TransferReceipt(
            id: UUID(),
            reference: "VIR-TEST-001",
            sourceAccountName: "Compte Courant",
            beneficiaryName: request.beneficiaryName,
            beneficiaryIBAN: request.beneficiaryIBAN,
            amount: request.amount,
            reason: request.reason,
            executedAt: Date()
        )
    }

    func fetchSavedBeneficiaries() async throws -> [Beneficiary] {
        return []
    }
}
