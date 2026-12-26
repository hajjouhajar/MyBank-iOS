import Foundation

enum ValidationError: LocalizedError, Equatable {
    case emptyField(String)
    case invalidEmail
    case passwordTooShort(minLength: Int)
    case invalidAmount
    case amountExceedsBalance(available: Double)
    case invalidIBAN

    var errorDescription: String? {
        switch self {
        case .emptyField(let field):
            return "Le champ \(field) est obligatoire."
        case .invalidEmail:
            return "Veuillez saisir une adresse e-mail valide."
        case .passwordTooShort(let minLength):
            return "Le mot de passe doit contenir au moins \(minLength) caractères."
        case .invalidAmount:
            return "Veuillez saisir un montant valide supérieur à 0."
        case .amountExceedsBalance(let available):
            return "Solde insuffisant. Disponible : \(available.formattedMAD)."
        case .invalidIBAN:
            return "Le RIB / IBAN saisi n'est pas valide."
        }
    }
}

enum Validators {
    static func validateEmail(_ email: String) throws {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw ValidationError.emptyField("identifiant ou e-mail")
        }
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        guard trimmed.range(of: pattern, options: .regularExpression) != nil else {
            throw ValidationError.invalidEmail
        }
    }

    static func validatePassword(_ password: String, minLength: Int = 6) throws {
        guard !password.isEmpty else {
            throw ValidationError.emptyField("mot de passe")
        }
        guard password.count >= minLength else {
            throw ValidationError.passwordTooShort(minLength: minLength)
        }
    }

    static func validateTransferAmount(_ amountText: String, availableBalance: Double) throws -> Double {
        let normalized = amountText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        guard let amount = Double(normalized), amount > 0 else {
            throw ValidationError.invalidAmount
        }
        guard amount <= availableBalance else {
            throw ValidationError.amountExceedsBalance(available: availableBalance)
        }
        return amount
    }

    static func validateBeneficiaryName(_ name: String) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw ValidationError.emptyField("nom du bénéficiaire")
        }
    }

    static func validateIBAN(_ iban: String) throws {
        let cleaned = iban.replacingOccurrences(of: " ", with: "")
        guard !cleaned.isEmpty else {
            throw ValidationError.emptyField("RIB / IBAN")
        }
        guard cleaned.count >= 14 else {
            throw ValidationError.invalidIBAN
        }
    }
}
