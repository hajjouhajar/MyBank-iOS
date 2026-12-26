import Foundation

struct TransferRequest: Codable, Equatable {
    let sourceAccountId: UUID
    let beneficiaryName: String
    let beneficiaryIBAN: String
    let amount: Double
    let reason: String
}

struct TransferReceipt: Codable, Identifiable, Equatable {
    let id: UUID
    let reference: String
    let sourceAccountName: String
    let beneficiaryName: String
    let beneficiaryIBAN: String
    let amount: Double
    let reason: String
    let executedAt: Date
}
