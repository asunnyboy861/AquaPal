import SwiftData
import Foundation

@MainActor
@Observable
class SettingsViewModel {
    var profile: UserProfile?
    var isEditingGoal = false
    var newGoalAmount: String = ""
    var iCloudSyncEnabled: Bool = false
    var showSyncAlert = false
    var syncAlertMessage = ""

    private var modelContext: ModelContext
    private let syncManager = SyncManager.shared

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.iCloudSyncEnabled = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
    }

    func load() {
        profile = fetchProfile()
        if let target = profile?.dailyTarget {
            newGoalAmount = "\(Int(target))"
        }
        iCloudSyncEnabled = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
    }

    func updateDailyTarget(_ amount: Double) {
        guard let profile = profile else { return }
        profile.dailyTarget = min(max(amount, 500), 5000)
        try? modelContext.save()
    }

    func toggleReminder() {
        guard let profile = profile else { return }
        profile.reminderEnabled.toggle()
        try? modelContext.save()
    }

    func toggleUnits() {
        guard let profile = profile else { return }
        profile.useOunces.toggle()
        try? modelContext.save()
    }

    func updateReminderStart(_ hour: Int) {
        guard let profile = profile else { return }
        profile.reminderStartHour = hour
        try? modelContext.save()
    }

    func updateReminderEnd(_ hour: Int) {
        guard let profile = profile else { return }
        profile.reminderEndHour = hour
        try? modelContext.save()
    }

    func saveGoal() {
        guard let amount = Double(newGoalAmount), amount > 0 else { return }
        updateDailyTarget(amount)
        isEditingGoal = false
    }

    func toggleICloudSync() {
        if iCloudSyncEnabled {
            iCloudSyncEnabled = false
            UserDefaults.standard.set(false, forKey: "iCloudSyncEnabled")
            syncAlertMessage = "iCloud sync has been disabled. Restart the app to apply changes."
            showSyncAlert = true
        } else {
            if syncManager.isICloudAvailable {
                iCloudSyncEnabled = true
                UserDefaults.standard.set(true, forKey: "iCloudSyncEnabled")
                syncAlertMessage = "iCloud sync has been enabled. Restart the app to start syncing your data."
                showSyncAlert = true
            } else {
                syncManager.checkICloudStatus()
                syncAlertMessage = syncManager.getSyncStatusDescription()
                showSyncAlert = true
            }
        }
        
        if let profile = profile {
            profile.iCloudSyncEnabled = iCloudSyncEnabled
            try? modelContext.save()
        }
    }

    func getSyncStatusDescription() -> String {
        return syncManager.getSyncStatusDescription()
    }

    func isICloudAvailable() -> Bool {
        return syncManager.isICloudAvailable
    }

    private func fetchProfile() -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return try? modelContext.fetch(descriptor).first
    }
}
