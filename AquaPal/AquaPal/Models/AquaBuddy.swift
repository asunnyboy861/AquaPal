import SwiftData
import Foundation

@Model
class AquaBuddy {
    var id: UUID = UUID()
    var name: String = "AquaPal"
    var level: Int = 1
    var xp: Int = 0
    var moodRaw: String = BuddyMood.happy.rawValue
    var appearanceRaw: String = BuddyAppearance.baby.rawValue
    var createdAt: Date = Date()
    var lastWaterTime: Date? = nil
    var consecutiveDays: Int = 0

    var mood: BuddyMood {
        get { BuddyMood(rawValue: moodRaw) ?? .happy }
        set { moodRaw = newValue.rawValue }
    }

    var appearance: BuddyAppearance {
        get { BuddyAppearance(rawValue: appearanceRaw) ?? .baby }
        set { appearanceRaw = newValue.rawValue }
    }

    var xpToNextLevel: Int {
        level * 100
    }

    var xpProgress: Double {
        guard xpToNextLevel > 0 else { return 0 }
        return Double(xp) / Double(xpToNextLevel)
    }

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.level = 1
        self.xp = 0
        self.moodRaw = BuddyMood.happy.rawValue
        self.appearanceRaw = BuddyAppearance.baby.rawValue
        self.createdAt = Date()
        self.lastWaterTime = nil
        self.consecutiveDays = 0
    }

    func addXP(_ amount: Int) {
        xp += amount
        while xp >= xpToNextLevel {
            xp -= xpToNextLevel
            levelUp()
        }
    }

    private func levelUp() {
        level += 1
        if level >= 40 {
            appearanceRaw = BuddyAppearance.legendary.rawValue
        } else if level >= 30 {
            appearanceRaw = BuddyAppearance.adult.rawValue
        } else if level >= 20 {
            appearanceRaw = BuddyAppearance.teen.rawValue
        } else if level >= 10 {
            appearanceRaw = BuddyAppearance.child.rawValue
        }
    }

    func updateMood(hoursSinceLastWater: Double, dailyProgress: Double) {
        if hoursSinceLastWater > 4 {
            moodRaw = BuddyMood.thirsty.rawValue
        } else if dailyProgress >= 1.0 {
            moodRaw = BuddyMood.ecstatic.rawValue
        } else if dailyProgress >= 0.7 {
            moodRaw = BuddyMood.happy.rawValue
        } else if dailyProgress >= 0.4 {
            moodRaw = BuddyMood.content.rawValue
        } else {
            moodRaw = BuddyMood.worried.rawValue
        }
    }
}
