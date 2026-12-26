import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var accounts: [BankAccount] = []
    @Published var recentTransactions: [Transaction] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let accountService: AccountServiceProtocol
    private let transactionService: TransactionServiceProtocol

    init(
        accountService: AccountServiceProtocol = AccountService(),
        transactionService: TransactionServiceProtocol = TransactionService()
    ) {
        self.accountService = accountService
        self.transactionService = transactionService
    }

    var totalBalance: Double {
        accounts.reduce(0) { $0 + $1.balance }
    }

    var primaryAccount: BankAccount? {
        accounts.first
    }

    func loadDashboard() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let fetchedAccounts = accountService.fetchAccounts()
            async let fetchedTransactions = transactionService.fetchTransactions(accountId: nil)

            self.accounts = try await fetchedAccounts
            self.recentTransactions = Array(try await fetchedTransactions.prefix(5))
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
