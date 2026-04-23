import SwiftUI

struct ProgressRingView: View {
    let progress: Double
    let consumed: Double
    let target: Double
    let useOunces: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.waterBlue.opacity(0.2), lineWidth: 16)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(
                        colors: [Color.waterBlue, Color.mintGreen],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(duration: 0.6), value: progress)

            VStack(spacing: 4) {
                Text(progress.percentageString)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.textPrimary)

                Text("\(consumed.volumeString(useOunces: useOunces)) / \(target.volumeString(useOunces: useOunces))")
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .frame(width: 200, height: 200)
    }
}
