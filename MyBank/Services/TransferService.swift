import Foundation

final class TransferService: TransferServiceProtocol {
    private let dataStore: MockDataStore

    init(dataStore: MockDataStore = .shared) {
        self.dataStore = dataStore
    }

    func executeTransfer(_ request: TransferRequest) async throws -> TransferReceipt {
        try await Task.sleep(nanoseconds: 600_000_000)
        return try await dataStore.applyTransfer(request)
    }

    func fetchSavedBeneficiaries() async throws -> [Beneficiary] {
        try await Task.sleep(nanoseconds: 200_000_000)
        return await dataStore.beneficiaries
    }
}
