import SwiftData
import Foundation

@MainActor
@Observable
class SettingsViewModel {
    var profile: UserProfile?
    var isEditingGoal = false
    var newGoalAmount: String = ""

    private var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func load() {
        profile = fetchProfile()
        if let target = profile?.dailyTarget {
            newGoalAmount = "\(Int(target))"
        }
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

    private func fetchProfile() -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return try? modelContext.fetch(descriptor).first
    }
}
