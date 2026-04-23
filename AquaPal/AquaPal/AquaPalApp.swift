import SwiftUI
import SwiftData

@main
struct AquaPalApp: App {
    @StateObject private var purchaseManager = PurchaseManager()

    var body: some Scene {
        WindowGroup {
            RootView(purchaseManager: purchaseManager)
        }
        .modelContainer(for: [WaterLog.self, AquaBuddy.self, DailyGoal.self, UserProfile.self])
    }
}
