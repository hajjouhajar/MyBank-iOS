import Foundation

enum TransactionType: String, Codable {
    case debit = "Débit"
    case credit = "Crédit"
}

enum TransactionStatus: String, Codable {
    case completed = "Effectuée"
    case pending = "En cours"
    case failed = "Échouée"
}

enum TransactionCategory: String, Codable, CaseIterable, Identifiable {
    case all = "Toutes"
    case transfer = "Virement"
    case shopping = "Achats"
    case food = "Restauration"
    case transport = "Transport"
    case salary = "Salaire"
    case utilities = "Factures"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .all: return "tray.full"
        case .transfer: return "arrow.left.arrow.right"
        case .shopping: return "bag"
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .salary: return "banknote"
        case .utilities: return "bolt.fill"
        }
    }
}

struct Transaction: Codable, Identifiable, Equatable {
    let id: UUID
    let accountId: UUID
    let title: String
    let merchant: String
    let amount: Double
    let date: Date
    let category: TransactionCategory
    let status: TransactionStatus
    let type: TransactionType
    let reference: String
}
