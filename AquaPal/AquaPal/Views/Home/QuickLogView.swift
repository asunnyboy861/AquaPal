import SwiftUI

struct QuickLogView: View {
    let amounts: (Double, Double, Double)
    let useOunces: Bool
    let onLog: (Double) -> Void

    var body: some View {
        HStack(spacing: 12) {
            QuickLogButton(
                icon: "drop.fill",
                amount: amounts.0,
                useOunces: useOunces,
                action: { onLog(amounts.0) }
            )
            QuickLogButton(
                icon: "drop.fill",
                amount: amounts.1,
                useOunces: useOunces,
                action: { onLog(amounts.1) }
            )
            QuickLogButton(
                icon: "drop.fill",
                amount: amounts.2,
                useOunces: useOunces,
                action: { onLog(amounts.2) }
            )
        }
    }
}

struct QuickLogButton: View {
    let icon: String
    let amount: Double
    let useOunces: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Color.waterBlue)

                Text(amount.volumeString(useOunces: useOunces))
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.waterBlue.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
