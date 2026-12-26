import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: UUID
    let fullName: String
    let email: String
    let phoneNumber: String
    let customerNumber: String
    let tier: String
}
