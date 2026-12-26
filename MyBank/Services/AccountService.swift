import Foundation

final class AccountService: AccountServiceProtocol {
    private let dataStore: MockDataStore

    init(dataStore: MockDataStore = .shared) {
        self.dataStore = dataStore
    }

    func fetchAccounts() async throws -> [BankAccount] {
        try await Task.sleep(nanoseconds: 350_000_000)
        return await dataStore.getAccounts()
    }

    func fetchAccount(by id: UUID) async throws -> BankAccount {
        try await Task.sleep(nanoseconds: 200_000_000)
        guard let account = await dataStore.getAccount(id: id) else {
            throw APIError.httpError(statusCode: 404)
        }
        return account
    }
}
