import SwiftUI

struct TransactionDetailView: View {
    let transaction: Transaction

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Text(transaction.type == .credit ? "+\(transaction.amount.formattedMAD)" : "-\(transaction.amount.formattedMAD)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(transaction.type == .credit ? AppColors.success : AppColors.midnightBlue)
                    Text(transaction.title)
                        .font(.headline)
                        .foregroundColor(AppColors.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }

            Section("Détails de l'opération") {
                LabeledContent("Commerçant / Tiers", value: transaction.merchant)
                LabeledContent("Date", value: transaction.date.formattedDateTime)
                LabeledContent("Catégorie", value: transaction.category.rawValue)
                LabeledContent("Type", value: transaction.type.rawValue)
                LabeledContent("Statut", value: transaction.status.rawValue)
                LabeledContent("Référence", value: transaction.reference)
            }
        }
        .navigationTitle("Détail")
        .navigationBarTitleDisplayMode(.inline)
    }
}
