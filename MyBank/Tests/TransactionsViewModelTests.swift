import XCTest
@testable import MyBank

@MainActor
final class TransactionsViewModelTests: XCTestCase {
    func testSearchAndCategoryFiltering() async {
        let service = MockTransactionService()
        let accountId = UUID()
        service.transactions = [
            Transaction(
                id: UUID(),
                accountId: accountId,
                title: "Marjane Market",
                merchant: "Marjane",
                amount: 250,
                date: Date(),
                category: .shopping,
                status: .completed,
                type: .debit,
                reference: "REF-1"
            ),
            Transaction(
                id: UUID(),
                accountId: accountId,
                title: "Salaire",
                merchant: "Entreprise",
                amount: 12000,
                date: Date(),
                category: .salary,
                status: .completed,
                type: .credit,
                reference: "REF-2"
            )
        ]

        let vm = TransactionsViewModel(transactionService: service)
        await vm.loadTransactions()

        XCTAssertEqual(vm.filteredTransactions.count, 2)

        vm.selectedCategory = .shopping
        XCTAssertEqual(vm.filteredTransactions.count, 1)
        XCTAssertEqual(vm.filteredTransactions.first?.title, "Marjane Market")

        vm.selectedCategory = .all
        vm.searchText = "salaire"
        XCTAssertEqual(vm.filteredTransactions.count, 1)
        XCTAssertEqual(vm.filteredTransactions.first?.title, "Salaire")
    }

    func testLoadTransactionsFailureSetsError() async {
        let service = MockTransactionService()
        service.shouldFail = true
        let vm = TransactionsViewModel(transactionService: service)

        await vm.loadTransactions()

        XCTAssertTrue(vm.transactions.isEmpty)
        XCTAssertNotNil(vm.errorMessage)
    }
}
