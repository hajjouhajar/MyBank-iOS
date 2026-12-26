import SwiftUI

struct TransferReviewView: View {
    @ObservedObject var viewModel: TransferViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Récapitulatif") {
                    if let account = viewModel.selectedAccount {
                        LabeledContent("Compte source", value: account.name)
                    }
                    LabeledContent("Bénéficiaire", value: viewModel.beneficiaryName)
                    LabeledContent("IBAN", value: viewModel.beneficiaryIBAN.maskedAccountNumber)
                    if let amount = viewModel.parsedAmount {
                        LabeledContent("Montant", value: amount.formattedMAD)
                    }
                    LabeledContent("Motif", value: viewModel.reason.isEmpty ? "Virement standard" : viewModel.reason)
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(AppColors.danger)
                    }
                }

                Section {
                    PrimaryButton(title: "Confirmer le virement", isLoading: viewModel.isSubmitting) {
                        Task {
                            await viewModel.confirmTransfer()
                        }
                    }
                }
            }
            .navigationTitle("Confirmation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Modifier") {
                        dismiss()
                    }
                }
            }
        }
    }
}
