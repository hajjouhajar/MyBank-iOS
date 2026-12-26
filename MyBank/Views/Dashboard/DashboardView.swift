import SwiftUI

struct DashboardView: View {
    let user: User
    @StateObject private var viewModel = DashboardViewModel()
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.accounts.isEmpty {
                    LoadingView(message: "Chargement du tableau de bord...")
                } else if let error = viewModel.errorMessage, viewModel.accounts.isEmpty {
                    ErrorStateView(message: error) {
                        Task { await viewModel.loadDashboard() }
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            headerCard

                            if let primary = viewModel.primaryAccount {
                                VirtualCardView(account: primary, holderName: user.fullName)
                            }

                            quickActionsSection

                            recentTransactionsSection
                        }
                        .padding()
                    }
                    .background(AppColors.softBackground)
                    .refreshable {
                        await viewModel.loadDashboard()
                    }
                }
            }
            .navigationTitle("Tableau de bord")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.loadDashboard()
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Solde total disponible")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.85))

            Text(viewModel.totalBalance.formattedMAD)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            HStack {
                if let primary = viewModel.primaryAccount {
                    Text("\(primary.type.rawValue) • \(primary.accountNumber.maskedAccountNumber)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Text("\(viewModel.accounts.count) comptes actifs")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(
                colors: [AppColors.emeraldDark, AppColors.emerald],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(18)
    }

    private var quickActionsSection: some View {
        HStack(spacing: 12) {
            QuickActionButton(title: "Virement", icon: "arrow.left.arrow.right") {
                coordinator.selectedTab = .transfer
            }
            QuickActionButton(title: "Comptes", icon: "creditcard") {
                coordinator.selectedTab = .accounts
            }
            QuickActionButton(title: "Historique", icon: "list.bullet") {
                coordinator.selectedTab = .transactions
            }
        }
    }

    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Dernières opérations")
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
                Button("Tout voir") {
                    coordinator.selectedTab = .transactions
                }
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.royalBlue)
            }

            if viewModel.recentTransactions.isEmpty {
                EmptyStateView(
                    icon: "tray",
                    title: "Aucune opération récente",
                    subtitle: "Vos dernières transactions apparaîtront ici."
                )
            } else {
                VStack(spacing: 8) {
                    ForEach(viewModel.recentTransactions) { transaction in
                        TransactionRowView(transaction: transaction)
                        if transaction.id != viewModel.recentTransactions.last?.id {
                            Divider()
                        }
                    }
                }
                .padding()
                .background(AppColors.cardBackground)
                .cornerRadius(16)
            }
        }
    }
}

private struct QuickActionButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(AppColors.royalBlue)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppColors.cardBackground)
            .cornerRadius(14)
        }
    }
}
