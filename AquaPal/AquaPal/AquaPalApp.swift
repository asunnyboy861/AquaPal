import SwiftUI
import SwiftData

@main
struct AquaPalApp: App {
    @StateObject private var purchaseManager = PurchaseManager()
    @State private var modelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            WaterLog.self,
            AquaBuddy.self,
            DailyGoal.self,
            UserProfile.self
        ])
        
        let iCloudSyncEnabled = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
        
        let configuration: ModelConfiguration
        if iCloudSyncEnabled {
            configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                allowsSave: true,
                groupContainer: .identifier("iCloud.com.zzoutuo.AquaPal"),
                cloudKitDatabase: .private("iCloud.com.zzoutuo.AquaPal")
            )
        } else {
            configuration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                allowsSave: true
            )
        }
        
        do {
            _modelContainer = State(initialValue: try ModelContainer(
                for: schema,
                configurations: configuration
            ))
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(purchaseManager: purchaseManager)
        }
        .modelContainer(modelContainer)
    }
}
