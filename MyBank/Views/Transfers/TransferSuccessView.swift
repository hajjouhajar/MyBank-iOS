import SwiftUI

struct TransferSuccessView: View {
    let receipt: TransferReceipt
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(AppColors.success)

            VStack(spacing: 6) {
                Text("Virement effectué")
                    .font(.title2.bold())
                    .foregroundColor(AppColors.textPrimary)
                Text(receipt.amount.formattedMAD)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.midnightBlue)
            }

            VStack(spacing: 12) {
                LabeledContent("Bénéficiaire", value: receipt.beneficiaryName)
                LabeledContent("Compte débité", value: receipt.sourceAccountName)
                LabeledContent("Référence", value: receipt.reference)
                LabeledContent("Date", value: receipt.executedAt.formattedDateTime)
            }
            .padding()
            .background(AppColors.cardBackground)
            .cornerRadius(16)
            .padding(.horizontal)

            Spacer()

            PrimaryButton(title: "Nouveau virement", action: onDone)
                .padding(.horizontal)
                .padding(.bottom)
        }
        .background(AppColors.softBackground)
    }
}
