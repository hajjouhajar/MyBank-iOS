import Foundation

struct Beneficiary: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let iban: String
    let bankName: String
}
