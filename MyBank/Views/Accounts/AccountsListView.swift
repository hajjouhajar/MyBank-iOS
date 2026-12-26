import SwiftUI

struct AccountsListView: View {
    @StateObject private var viewModel = AccountsViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.accounts.isEmpty {
                    LoadingView(message: "Chargement des comptes...")
                } else if let error = viewModel.errorMessage, viewModel.accounts.isEmpty {
                    ErrorStateView(message: error) {
                        Task { await viewModel.loadAccounts() }
                    }
                } else {
                    List(viewModel.accounts) { account in
                        NavigationLink(destination: AccountDetailView(account: account, viewModel: viewModel)) {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(account.name)
                                        .font(.headline)
                                        .foregroundColor(AppColors.textPrimary)
                                    Spacer()
                                    Text(account.type.rawValue)
                                        .font(.caption.weight(.medium))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(AppColors.royalBlue.opacity(0.1))
                                        .foregroundColor(AppColors.royalBlue)
                                        .cornerRadius(8)
                                }

                                Text(account.accountNumber.maskedAccountNumber)
                                    .font(.caption)
                                    .foregroundColor(AppColors.textSecondary)

                                Text(account.balance.formattedMAD)
                                    .font(.title3.bold())
                                    .foregroundColor(AppColors.midnightBlue)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .refreshable {
                        await viewModel.loadAccounts()
                    }
                }
            }
            .navigationTitle("Mes Comptes")
            .task {
                await viewModel.loadAccounts()
            }
        }
    }
}
