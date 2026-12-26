import SwiftUI

struct AccountDetailView: View {
    let account: BankAccount
    @ObservedObject var viewModel: AccountsViewModel

    var body: some View {
        List {
            Section("Informations du compte") {
                LabeledContent("Intitulé", value: account.name)
                LabeledContent("Type", value: account.type.rawValue)
                LabeledContent("Numéro", value: account.accountNumber.maskedAccountNumber)
                LabeledContent("Solde disponible", value: account.balance.formattedMAD)
            }

            Section("Historique des opérations") {
                if viewModel.isLoadingTransactions {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else if viewModel.selectedAccountTransactions.isEmpty {
                    EmptyStateView(
                        icon: "tray",
                        title: "Aucune opération",
                        subtitle: "Ce compte n'a pas encore d'opérations."
                    )
                } else {
                    ForEach(viewModel.selectedAccountTransactions) { transaction in
                        TransactionRowView(transaction: transaction)
                    }
                }
            }
        }
        .navigationTitle(account.type.rawValue)
        .task {
            await viewModel.loadTransactions(for: account.id)
        }
    }
}
