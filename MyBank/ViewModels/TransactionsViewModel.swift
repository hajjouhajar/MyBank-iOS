import Foundation

@MainActor
final class TransactionsViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: TransactionCategory = .all
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let transactionService: TransactionServiceProtocol

    init(transactionService: TransactionServiceProtocol = TransactionService()) {
        self.transactionService = transactionService
    }

    var filteredTransactions: [Transaction] {
        transactions.filter { transaction in
            let matchesCategory = selectedCategory == .all || transaction.category == selectedCategory
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesQuery = query.isEmpty
                || transaction.title.lowercased().contains(query)
                || transaction.merchant.lowercased().contains(query)
            return matchesCategory && matchesQuery
        }
    }

    func loadTransactions() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            transactions = try await transactionService.fetchTransactions(accountId: nil)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
