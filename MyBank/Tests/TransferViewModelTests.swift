import XCTest
@testable import MyBank

@MainActor
final class TransferViewModelTests: XCTestCase {
    func testTransferAmountExceedingBalanceFailsValidation() async {
        let accountService = MockAccountService()
        let transferService = MockTransferService()
        let vm = TransferViewModel(accountService: accountService, transferService: transferService)

        await vm.loadInitialData()
        vm.beneficiaryName = "Salma Bennani"
        vm.beneficiaryIBAN = "MA64011519000001205000123456"
        vm.amountText = "50000"

        vm.validateAndProceedToReview()

        XCTAssertFalse(vm.showReview)
        XCTAssertNotNil(vm.errorMessage)
    }

    func testConfirmedTransferUpdatesBalanceAndCreatesReceipt() async {
        let accountService = MockAccountService()
        let transferService = MockTransferService()
        transferService.accountService = accountService
        let vm = TransferViewModel(accountService: accountService, transferService: transferService)

        await vm.loadInitialData()
        vm.beneficiaryName = "Salma Bennani"
        vm.beneficiaryIBAN = "MA64011519000001205000123456"
        vm.amountText = "1500"
        vm.reason = "Loyer"

        await vm.confirmTransfer()

        XCTAssertNotNil(vm.receipt)
        XCTAssertEqual(accountService.accounts.first?.balance, 8_500.0)
        XCTAssertNil(vm.errorMessage)
    }
}
