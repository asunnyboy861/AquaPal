import SwiftData
import Foundation

@Model
class UserProfile {
    var id: UUID = UUID()
    var weightKg: Double = 70
    var isMale: Bool = true
    var activityLevelRaw: String = ActivityLevel.moderate.rawValue
    var dailyTarget: Double = 2500
    var useOunces: Bool = false
    var reminderEnabled: Bool = true
    var reminderStartHour: Int = 7
    var reminderEndHour: Int = 21
    var isOnboarded: Bool = false
    var quickLog1: Double = 250
    var quickLog2: Double = 500
    var quickLog3: Double = 350
    var iCloudSyncEnabled: Bool = false

    var activityLevel: ActivityLevel {
        get { ActivityLevel(rawValue: activityLevelRaw) ?? .moderate }
        set { activityLevelRaw = newValue.rawValue }
    }

    enum ActivityLevel: String, Codable, CaseIterable {
        case sedentary = "Sedentary"
        case light = "Lightly Active"
        case moderate = "Moderately Active"
        case active = "Active"
        case veryActive = "Very Active"
    }

    init() {
        self.id = UUID()
        self.weightKg = 70
        self.isMale = true
        self.activityLevelRaw = ActivityLevel.moderate.rawValue
        self.dailyTarget = 2500
        self.useOunces = false
        self.reminderEnabled = true
        self.reminderStartHour = 7
        self.reminderEndHour = 21
        self.isOnboarded = false
        self.quickLog1 = 250
        self.quickLog2 = 500
        self.quickLog3 = 350
        self.iCloudSyncEnabled = false
    }
}
