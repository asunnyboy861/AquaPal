import SwiftUI
import SwiftData
import CloudKit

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
        let iCloudAvailable = Self.checkICloudAvailability()
        
        let configuration: ModelConfiguration
        if iCloudSyncEnabled && iCloudAvailable {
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
            
            if iCloudSyncEnabled && !iCloudAvailable {
                UserDefaults.standard.set(false, forKey: "iCloudSyncEnabled")
            }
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
    
    private static func checkICloudAvailability() -> Bool {
        let container = CKContainer(identifier: "iCloud.com.zzoutuo.AquaPal")
        var isAvailable = false
        
        let semaphore = DispatchSemaphore(value: 0)
        
        Task {
            do {
                let status = try await container.accountStatus()
                isAvailable = (status == .available)
            } catch {
                isAvailable = false
            }
            semaphore.signal()
        }
        
        semaphore.wait()
        return isAvailable
    }

    var body: some Scene {
        WindowGroup {
            RootView(purchaseManager: purchaseManager)
        }
        .modelContainer(modelContainer)
    }
}
