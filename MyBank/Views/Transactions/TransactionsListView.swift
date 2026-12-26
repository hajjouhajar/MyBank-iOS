import SwiftUI

struct TransactionsListView: View {
    @StateObject private var viewModel = TransactionsViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                categoryFilterBar

                Group {
                    if viewModel.isLoading && viewModel.transactions.isEmpty {
                        LoadingView(message: "Chargement des opérations...")
                    } else if let error = viewModel.errorMessage, viewModel.transactions.isEmpty {
                        ErrorStateView(message: error) {
                            Task { await viewModel.loadTransactions() }
                        }
                    } else if viewModel.filteredTransactions.isEmpty {
                        EmptyStateView(
                            icon: "magnifyingglass",
                            title: "Aucun résultat",
                            subtitle: "Aucune transaction ne correspond à votre recherche."
                        )
                    } else {
                        List(viewModel.filteredTransactions) { transaction in
                            NavigationLink(destination: TransactionDetailView(transaction: transaction)) {
                                TransactionRowView(transaction: transaction)
                            }
                        }
                        .listStyle(.plain)
                        .refreshable {
                            await viewModel.loadTransactions()
                        }
                    }
                }
            }
            .navigationTitle("Transactions")
            .searchable(text: $viewModel.searchText, prompt: "Rechercher par libellé...")
            .task {
                await viewModel.loadTransactions()
            }
        }
    }

    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TransactionCategory.allCases) { category in
                    let isSelected = viewModel.selectedCategory == category
                    Button {
                        viewModel.selectedCategory = category
                    } label: {
                        Text(category.rawValue)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(isSelected ? AppColors.royalBlue : AppColors.softBackground)
                            .foregroundColor(isSelected ? .white : AppColors.textPrimary)
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
        .background(Color.white)
    }
}
