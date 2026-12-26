import SwiftUI

struct VirtualCardView: View {
    let account: BankAccount
    let holderName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("MyBank Premier")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "wave.3.right")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.85))
            }

            Text("•••• •••• •••• \(account.cardLastFour)")
                .font(.title3.monospacedDigit().weight(.semibold))
                .foregroundColor(.white)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("TITULAIRE")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                    Text(holderName.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("EXPIRE")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                    Text(account.cardExpiry)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color(red: 0.02, green: 0.18, blue: 0.14), AppColors.emeraldDark],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(18)
        .shadow(color: AppColors.midnightBlue.opacity(0.25), radius: 12, y: 6)
    }
}
