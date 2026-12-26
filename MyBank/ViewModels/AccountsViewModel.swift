import Foundation

@MainActor
final class AccountsViewModel: ObservableObject {
    @Published var accounts: [BankAccount] = []
    @Published var selectedAccountTransactions: [Transaction] = []
    @Published var isLoading: Bool = false
    @Published var isLoadingTransactions: Bool = false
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

    func loadAccounts() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            accounts = try await accountService.fetchAccounts()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadTransactions(for accountId: UUID) async {
        isLoadingTransactions = true
        defer { isLoadingTransactions = false }

        do {
            selectedAccountTransactions = try await transactionService.fetchTransactions(accountId: accountId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
