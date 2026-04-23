import SwiftUI

struct AchievementsView: View {
    let streak: Int
    let totalDays: Int
    let buddyLevel: Int

    var badges: [Badge] {
        [
            Badge(icon: "drop.fill", title: String(localized: "First Sip"), description: String(localized: "Log your first drink"), isUnlocked: totalDays >= 1),
            Badge(icon: "flame.fill", title: String(localized: "3-Day Streak"), description: String(localized: "Hit your goal 3 days in a row"), isUnlocked: streak >= 3),
            Badge(icon: "flame.fill", title: String(localized: "7-Day Streak"), description: String(localized: "Hit your goal 7 days in a row"), isUnlocked: streak >= 7),
            Badge(icon: "flame.fill", title: String(localized: "30-Day Streak"), description: String(localized: "Hit your goal 30 days in a row"), isUnlocked: streak >= 30),
            Badge(icon: "star.fill", title: String(localized: "Level 10"), description: String(localized: "Reach buddy level 10"), isUnlocked: buddyLevel >= 10),
            Badge(icon: "star.fill", title: String(localized: "Level 25"), description: String(localized: "Reach buddy level 25"), isUnlocked: buddyLevel >= 25),
            Badge(icon: "star.fill", title: String(localized: "Level 50"), description: String(localized: "Reach buddy level 50"), isUnlocked: buddyLevel >= 50),
            Badge(icon: "trophy.fill", title: String(localized: "Week Warrior"), description: String(localized: "Log drinks for 7 consecutive days"), isUnlocked: totalDays >= 7),
            Badge(icon: "heart.fill", title: String(localized: "Hydration Hero"), description: String(localized: "Log drinks for 30 days"), isUnlocked: totalDays >= 30),
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(badges) { badge in
                        BadgeCard(badge: badge)
                    }
                }
                .padding()
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle(String(localized: "Achievements"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct Badge: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
    let isUnlocked: Bool
}

struct BadgeCard: View {
    let badge: Badge

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: badge.icon)
                .font(.title)
                .foregroundStyle(badge.isUnlocked ? Color.warmOrange : Color.gray.opacity(0.3))

            Text(badge.title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(badge.isUnlocked ? Color.textPrimary : Color.textSecondary)
                .multilineTextAlignment(.center)

            Text(badge.description)
                .font(.caption2)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        .opacity(badge.isUnlocked ? 1.0 : 0.6)
    }
}
