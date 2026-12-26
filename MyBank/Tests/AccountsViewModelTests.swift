import XCTest
@testable import MyBank

@MainActor
final class AccountsViewModelTests: XCTestCase {
    func testLoadAccountsSuccess() async {
        let accountService = MockAccountService()
        let vm = AccountsViewModel(accountService: accountService, transactionService: MockTransactionService())

        await vm.loadAccounts()

        XCTAssertEqual(vm.accounts.count, 1)
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isLoading)
    }

    func testLoadAccountsFailureSetsError() async {
        let accountService = MockAccountService()
        accountService.shouldFail = true
        let vm = AccountsViewModel(accountService: accountService, transactionService: MockTransactionService())

        await vm.loadAccounts()

        XCTAssertTrue(vm.accounts.isEmpty)
        XCTAssertNotNil(vm.errorMessage)
    }
}
