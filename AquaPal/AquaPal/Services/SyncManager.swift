import Foundation
import CloudKit
import SwiftUI

@MainActor
@Observable
final class SyncManager {
    static let shared = SyncManager()
    
    var isICloudAvailable: Bool = false
    var syncStatus: SyncStatus = .notChecked
    var lastSyncDate: Date?
    var errorMessage: String?
    
    private let containerIdentifier = "iCloud.com.zzoutuo.AquaPal"
    private var container: CKContainer?
    
    enum SyncStatus: Equatable {
        case notChecked
        case checking
        case available
        case notAvailable
        case error(String)
    }
    
    private init() {
        checkICloudStatus()
    }
    
    func checkICloudStatus() {
        syncStatus = .checking
        
        container = CKContainer(identifier: containerIdentifier)
        
        Task {
            do {
                let status = try await container?.accountStatus()
                
                await MainActor.run {
                    switch status {
                    case .available:
                        self.isICloudAvailable = true
                        self.syncStatus = .available
                        self.errorMessage = nil
                    case .noAccount:
                        self.isICloudAvailable = false
                        self.syncStatus = .notAvailable
                        self.errorMessage = "No iCloud account signed in. Please sign in to iCloud in Settings."
                    case .restricted:
                        self.isICloudAvailable = false
                        self.syncStatus = .notAvailable
                        self.errorMessage = "iCloud access is restricted on this device."
                    case .couldNotDetermine:
                        self.isICloudAvailable = false
                        self.syncStatus = .notAvailable
                        self.errorMessage = "Could not determine iCloud status."
                    case .temporarilyUnavailable:
                        self.isICloudAvailable = false
                        self.syncStatus = .notAvailable
                        self.errorMessage = "iCloud is temporarily unavailable."
                    case .none:
                        self.isICloudAvailable = false
                        self.syncStatus = .notAvailable
                        self.errorMessage = "iCloud status unknown."
                    default:
                        self.isICloudAvailable = false
                        self.syncStatus = .notAvailable
                        self.errorMessage = "iCloud status unknown."
                    }
                }
            } catch {
                await MainActor.run {
                    self.isICloudAvailable = false
                    self.syncStatus = .error(error.localizedDescription)
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func enableICloudSync() async -> Bool {
        guard isICloudAvailable else {
            checkICloudStatus()
            return false
        }
        
        do {
            let zoneID = CKRecordZone.default().zoneID
            _ = try await container?.privateCloudDatabase.recordZone(for: zoneID)
            lastSyncDate = Date()
            return true
        } catch {
            errorMessage = "Failed to enable iCloud sync: \(error.localizedDescription)"
            return false
        }
    }
    
    func getSyncStatusDescription() -> String {
        switch syncStatus {
        case .notChecked:
            return "Checking iCloud status..."
        case .checking:
            return "Checking iCloud status..."
        case .available:
            return "iCloud is available"
        case .notAvailable:
            return errorMessage ?? "iCloud is not available"
        case .error(let message):
            return "Error: \(message)"
        }
    }
}
