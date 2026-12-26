import Foundation

@MainActor
final class TransferViewModel: ObservableObject {
    @Published var accounts: [BankAccount] = []
    @Published var beneficiaries: [Beneficiary] = []
    @Published var selectedAccountId: UUID?
    @Published var beneficiaryName: String = ""
    @Published var beneficiaryIBAN: String = ""
    @Published var amountText: String = ""
    @Published var reason: String = ""

    @Published var isLoading: Bool = false
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String?
    @Published var showReview: Bool = false
    @Published var receipt: TransferReceipt?

    private let accountService: AccountServiceProtocol
    private let transferService: TransferServiceProtocol

    init(
        accountService: AccountServiceProtocol = AccountService(),
        transferService: TransferServiceProtocol = TransferService()
    ) {
        self.accountService = accountService
        self.transferService = transferService
    }

    var selectedAccount: BankAccount? {
        accounts.first { $0.id == selectedAccountId }
    }

    var parsedAmount: Double? {
        let normalized = amountText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    func loadInitialData() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let fetchedAccounts = accountService.fetchAccounts()
            async let fetchedBeneficiaries = transferService.fetchSavedBeneficiaries()

            accounts = try await fetchedAccounts
            beneficiaries = try await fetchedBeneficiaries
            if selectedAccountId == nil {
                selectedAccountId = accounts.first?.id
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func selectBeneficiary(_ beneficiary: Beneficiary) {
        beneficiaryName = beneficiary.name
        beneficiaryIBAN = beneficiary.iban
        errorMessage = nil
    }

    func validateAndProceedToReview() {
        errorMessage = nil
        guard let account = selectedAccount else {
            errorMessage = "Veuillez sélectionner un compte source."
            return
        }

        do {
            try Validators.validateBeneficiaryName(beneficiaryName)
            try Validators.validateIBAN(beneficiaryIBAN)
            _ = try Validators.validateTransferAmount(amountText, availableBalance: account.balance)
            showReview = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func confirmTransfer() async {
        guard let account = selectedAccount else { return }
        errorMessage = nil
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let amount = try Validators.validateTransferAmount(amountText, availableBalance: account.balance)
            let request = TransferRequest(
                sourceAccountId: account.id,
                beneficiaryName: beneficiaryName.trimmingCharacters(in: .whitespacesAndNewlines),
                beneficiaryIBAN: beneficiaryIBAN.replacingOccurrences(of: " ", with: ""),
                amount: amount,
                reason: reason.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            receipt = try await transferService.executeTransfer(request)
            showReview = false
            await loadInitialData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetForm() {
        beneficiaryName = ""
        beneficiaryIBAN = ""
        amountText = ""
        reason = ""
        errorMessage = nil
        receipt = nil
    }
}
