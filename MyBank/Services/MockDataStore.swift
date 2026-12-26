import Foundation

/// Thread-safe in-memory store for demo banking data.
/// Allows simulated transfers to update balances and append transactions locally.
actor MockDataStore {
    static let shared = MockDataStore()

    let demoUser = User(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        fullName: "Youssef El Amrani",
        email: AppConstants.demoEmail,
        phoneNumber: "+212 6 12 34 56 78",
        customerNumber: "MB-849201",
        tier: "Client Premier"
    )

    private(set) var accounts: [BankAccount]
    private(set) var transactions: [Transaction]
    let beneficiaries: [Beneficiary]

    init() {
        let checkingId = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let savingsId = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
        let proId = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!

        self.accounts = [
            BankAccount(
                id: checkingId,
                name: "Compte Chèque Principal",
                type: .checking,
                accountNumber: "007810000451290001234567",
                iban: "MA64007810000451290001234567",
                balance: 24_850.75,
                currency: AppConstants.currencyCode,
                cardLastFour: "4829",
                cardExpiry: "09/28"
            ),
            BankAccount(
                id: savingsId,
                name: "Compte Épargne Avenir",
                type: .savings,
                accountNumber: "007810000998120007654321",
                iban: "MA64007810000998120007654321",
                balance: 68_400.00,
                currency: AppConstants.currencyCode,
                cardLastFour: "1094",
                cardExpiry: "11/27"
            ),
            BankAccount(
                id: proId,
                name: "Compte Auto-Entrepreneur",
                type: .business,
                accountNumber: "007810000332110009988776",
                iban: "MA64007810000332110009988776",
                balance: 12_300.50,
                currency: AppConstants.currencyCode,
                cardLastFour: "7731",
                cardExpiry: "04/29"
            )
        ]

        let now = Date()
        self.transactions = [
            Transaction(
                id: UUID(),
                accountId: checkingId,
                title: "Virement Salaire Mensuel",
                merchant: "TechSolutions Maroc",
                amount: 14_500.00,
                date: now.addingTimeInterval(-86400 * 1),
                category: .salary,
                status: .completed,
                type: .credit,
                reference: "VIR-2026-0912"
            ),
            Transaction(
                id: UUID(),
                accountId: checkingId,
                title: "Marjane Market",
                merchant: "Marjane Holding",
                amount: 482.50,
                date: now.addingTimeInterval(-86400 * 2),
                category: .shopping,
                status: .completed,
                type: .debit,
                reference: "POS-883412"
            ),
            Transaction(
                id: UUID(),
                accountId: checkingId,
                title: "Facture Fibre Optique",
                merchant: "Maroc Telecom",
                amount: 399.00,
                date: now.addingTimeInterval(-86400 * 4),
                category: .utilities,
                status: .completed,
                type: .debit,
                reference: "FAC-449102"
            ),
            Transaction(
                id: UUID(),
                accountId: checkingId,
                title: "Café & Déjeuner",
                merchant: "Paul Casablanca",
                amount: 145.00,
                date: now.addingTimeInterval(-86400 * 5),
                category: .food,
                status: .completed,
                type: .debit,
                reference: "POS-771204"
            ),
            Transaction(
                id: UUID(),
                accountId: checkingId,
                title: "Carburant Station",
                merchant: "Afriquia",
                amount: 350.00,
                date: now.addingTimeInterval(-86400 * 7),
                category: .transport,
                status: .completed,
                type: .debit,
                reference: "POS-662019"
            ),
            Transaction(
                id: UUID(),
                accountId: savingsId,
                title: "Épargne Automatique",
                merchant: "Virement interne",
                amount: 2_500.00,
                date: now.addingTimeInterval(-86400 * 10),
                category: .transfer,
                status: .completed,
                type: .credit,
                reference: "VIR-INT-102"
            )
        ]

        self.beneficiaries = [
            Beneficiary(
                id: UUID(),
                name: "Salma Bennani",
                iban: "MA64011519000001205000123456",
                bankName: "Attijariwafa Bank"
            ),
            Beneficiary(
                id: UUID(),
                name: "Karim Tazi",
                iban: "MA64022780000004500000987654",
                bankName: "BMCE Bank of Africa"
            ),
            Beneficiary(
                id: UUID(),
                name: "Nadia Chraibi",
                iban: "MA64013640000007800000456789",
                bankName: "CIH Bank"
            )
        ]
    }

    func getAccounts() -> [BankAccount] {
        accounts
    }

    func getAccount(id: UUID) -> BankAccount? {
        accounts.first { $0.id == id }
    }

    func getTransactions(accountId: UUID? = nil) -> [Transaction] {
        let filtered = accountId == nil
            ? transactions
            : transactions.filter { $0.accountId == accountId }
        return filtered.sorted { $0.date > $1.date }
    }

    func applyTransfer(_ request: TransferRequest) throws -> TransferReceipt {
        guard let index = accounts.firstIndex(where: { $0.id == request.sourceAccountId }) else {
            throw APIError.httpError(statusCode: 404)
        }
        guard accounts[index].balance >= request.amount else {
            throw ValidationError.amountExceedsBalance(available: accounts[index].balance)
        }

        accounts[index].balance -= request.amount
        let reference = "VIR-\(Int.random(in: 100000...999999))"

        let newTransaction = Transaction(
            id: UUID(),
            accountId: request.sourceAccountId,
            title: "Virement vers \(request.beneficiaryName)",
            merchant: request.reason.isEmpty ? "Virement bancaire" : request.reason,
            amount: request.amount,
            date: Date(),
            category: .transfer,
            status: .completed,
            type: .debit,
            reference: reference
        )
        transactions.insert(newTransaction, at: 0)

        return TransferReceipt(
            id: UUID(),
            reference: reference,
            sourceAccountName: accounts[index].name,
            beneficiaryName: request.beneficiaryName,
            beneficiaryIBAN: request.beneficiaryIBAN,
            amount: request.amount,
            reason: request.reason.isEmpty ? "Virement standard" : request.reason,
            executedAt: Date()
        )
    }
}
