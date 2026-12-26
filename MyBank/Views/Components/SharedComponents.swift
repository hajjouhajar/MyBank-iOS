import SwiftUI

struct LoadingView: View {
    var message: String = "Chargement..."

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(AppColors.royalBlue)
            Text(message)
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct ErrorStateView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundColor(AppColors.warning)

            Text("Une erreur est survenue")
                .font(.headline)
                .foregroundColor(AppColors.textPrimary)

            Text(message)
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)

            Button("Réessayer", action: retryAction)
                .buttonStyle(.borderedProminent)
                .tint(AppColors.royalBlue)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 38))
                .foregroundColor(AppColors.textSecondary.opacity(0.6))
            Text(title)
                .font(.headline)
                .foregroundColor(AppColors.textPrimary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(title)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppColors.royalBlue)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(isLoading)
    }
}

struct TransactionRowView: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppColors.royalBlue.opacity(0.1))
                    .frame(width: 42, height: 42)
                Image(systemName: transaction.category.iconName)
                    .foregroundColor(AppColors.royalBlue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColors.textPrimary)
                Text("\(transaction.merchant) • \(transaction.date.formattedShortDate)")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            Text(formattedAmount)
                .font(.subheadline.weight(.bold))
                .foregroundColor(transaction.type == .credit ? AppColors.success : AppColors.textPrimary)
        }
        .padding(.vertical, 4)
    }

    private var formattedAmount: String {
        let sign = transaction.type == .credit ? "+" : "-"
        return "\(sign)\(transaction.amount.formattedMAD)"
    }
}
