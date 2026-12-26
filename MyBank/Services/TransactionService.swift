import Foundation

final class TransactionService: TransactionServiceProtocol {
    private let dataStore: MockDataStore

    init(dataStore: MockDataStore = .shared) {
        self.dataStore = dataStore
    }

    func fetchTransactions(accountId: UUID? = nil) async throws -> [Transaction] {
        try await Task.sleep(nanoseconds: 350_000_000)
        return await dataStore.getTransactions(accountId: accountId)
    }
}
