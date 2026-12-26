import Foundation

enum AccountType: String, Codable, CaseIterable {
    case checking = "Compte Courant"
    case savings = "Compte Épargne"
    case business = "Compte Pro"
}

struct BankAccount: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let type: AccountType
    let accountNumber: String
    let iban: String
    var balance: Double
    let currency: String
    let cardLastFour: String
    let cardExpiry: String
}
