import SwiftUI
import SwiftData

struct RootView: View {
    @ObservedObject var purchaseManager: PurchaseManager
    @Environment(\.modelContext) private var modelContext
    @State private var isOnboarded: Bool? = nil
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            if let isOnboarded, isOnboarded {
                mainTabView
            } else if let isOnboarded, !isOnboarded {
                OnboardingView(modelContext: modelContext) {
                    self.isOnboarded = true
                }
            } else {
                splashScreen
            }
        }
        .onAppear {
            checkOnboarding()
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(modelContext: modelContext, isPro: Binding(
                get: { purchaseManager.isPro },
                set: { _ in }
            ))
            .tabItem {
                Label(String(localized: "Home"), systemImage: "house.fill")
            }
            .tag(0)

            BuddyDetailView(modelContext: modelContext)
                .tabItem {
                    Label(String(localized: "Buddy"), systemImage: "drop.fill")
                }
                .tag(1)

            HistoryView(modelContext: modelContext)
                .tabItem {
                    Label(String(localized: "History"), systemImage: "chart.bar.fill")
                }
                .tag(2)

            AchievementsView(
                streak: 0,
                totalDays: 0,
                buddyLevel: 1
            )
            .tabItem {
                Label(String(localized: "Badges"), systemImage: "trophy.fill")
            }
            .tag(3)

            SettingsView(
                modelContext: modelContext,
                isPro: Binding(
                    get: { purchaseManager.isPro },
                    set: { _ in }
                ),
                purchaseManager: purchaseManager
            )
            .tabItem {
                Label(String(localized: "Settings"), systemImage: "gearshape.fill")
            }
            .tag(4)
        }
        .tint(Color.waterBlue)
    }

    private var splashScreen: some View {
        ZStack {
            LinearGradient(
                colors: [Color.waterBlue.opacity(0.3), Color.waterBlue.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Color.waterBlue)

                Text("AquaPal")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.textPrimary)
            }
        }
    }

    private func checkOnboarding() {
        let descriptor = FetchDescriptor<UserProfile>()
        let profile = try? modelContext.fetch(descriptor).first
        isOnboarded = profile?.isOnboarded
    }
}
