import SwiftUI

struct BuddyAreaView: View {
    let mood: BuddyMood
    let appearance: BuddyAppearance
    let level: Int
    let buddyName: String

    @State private var isBouncing = false

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.waterBlue.opacity(0.3), Color.waterBlue.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: appearance.iconName)
                    .font(.system(size: 50))
                    .foregroundStyle(Color.waterBlue)
                    .offset(y: isBouncing ? -5 : 5)
                    .animation(
                        .easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                        value: isBouncing
                    )
            }
            .onAppear { isBouncing = true }

            Text(mood.emoji)
                .font(.title2)

            Text(buddyName)
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            Text("Lv.\(level)")
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color.waterBlue.opacity(0.15))
                .clipShape(Capsule())
        }
    }
}
