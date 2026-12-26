import SwiftUI

struct TransferFormView: View {
    @StateObject private var viewModel = TransferViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.accounts.isEmpty {
                    LoadingView(message: "Préparation du virement...")
                } else if let receipt = viewModel.receipt {
                    TransferSuccessView(receipt: receipt) {
                        viewModel.resetForm()
                    }
                } else {
                    Form {
                        Section("Compte à débiter") {
                            Picker("Compte source", selection: $viewModel.selectedAccountId) {
                                ForEach(viewModel.accounts) { account in
                                    Text("\(account.name) (\(account.balance.formattedMAD))")
                                        .tag(Optional(account.id))
                                }
                            }
                        }

                        if !viewModel.beneficiaries.isEmpty {
                            Section("Bénéficiaires enregistrés") {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(viewModel.beneficiaries) { beneficiary in
                                            Button {
                                                viewModel.selectBeneficiary(beneficiary)
                                            } label: {
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(beneficiary.name)
                                                        .font(.caption.weight(.semibold))
                                                    Text(beneficiary.bankName)
                                                        .font(.caption2)
                                                        .foregroundColor(AppColors.textSecondary)
                                                }
                                                .padding(10)
                                                .background(AppColors.softBackground)
                                                .cornerRadius(10)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }

                        Section("Bénéficiaire") {
                            TextField("Nom complet", text: $viewModel.beneficiaryName)
                            TextField("RIB / IBAN", text: $viewModel.beneficiaryIBAN)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                        }

                        Section("Montant et motif") {
                            TextField("Montant en MAD", text: $viewModel.amountText)
                                .keyboardType(.decimalPad)
                            TextField("Motif (optionnel)", text: $viewModel.reason)
                        }

                        if let error = viewModel.errorMessage {
                            Section {
                                Text(error)
                                    .font(.caption)
                                    .foregroundColor(AppColors.danger)
                            }
                        }

                        Section {
                            PrimaryButton(title: "Vérifier le virement") {
                                viewModel.validateAndProceedToReview()
                            }
                        }
                    }
                    .sheet(isPresented: $viewModel.showReview) {
                        TransferReviewView(viewModel: viewModel)
                    }
                }
            }
            .navigationTitle("Virement")
            .task {
                await viewModel.loadInitialData()
            }
        }
    }
}
