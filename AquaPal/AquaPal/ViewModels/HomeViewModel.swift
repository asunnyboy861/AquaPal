import SwiftData
import Foundation

@MainActor
@Observable
class HomeViewModel {
    var todayLogs: [WaterLog] = []
    var todayTotal: Double = 0
    var dailyProgress: Double = 0
    var dailyGoal: DailyGoal?
    var buddy: AquaBuddy?
    var profile: UserProfile?
    var showDrinkPicker = false
    var showCustomInput = false
    var customAmount: String = ""

    private let waterLogRepo: WaterLogRepository
    private let buddyRepo: BuddyRepository
    private let goalRepo: GoalRepository
    private let healthKitRepo: HealthKitRepository
    private let reminderEngine = SmartReminderEngine()

    init(modelContext: ModelContext) {
        self.waterLogRepo = WaterLogRepository(modelContext: modelContext)
        self.buddyRepo = BuddyRepository(modelContext: modelContext)
        self.goalRepo = GoalRepository(modelContext: modelContext)
        self.healthKitRepo = HealthKitRepository()
    }

    func load() {
        profile = fetchProfile(modelContext: waterLogRepo.modelContext)
        let targetAmount = profile?.dailyTarget ?? 2500
        dailyGoal = goalRepo.fetchOrCreate(targetAmount: targetAmount)
        buddy = buddyRepo.fetchOrCreate()
        todayLogs = waterLogRepo.fetchToday()
        todayTotal = waterLogRepo.todayTotal()
        updateProgress()
        updateBuddyMood()
    }

    func logWater(amount: Double, drinkType: DrinkType) {
        let log = waterLogRepo.create(amount: amount, drinkType: drinkType)
        todayLogs.insert(log, at: 0)
        todayTotal = waterLogRepo.todayTotal()
        updateProgress()

        if let goal = dailyGoal {
            goalRepo.updateGoal(goal, consumedAmount: todayTotal)
        }

        if let buddy = buddy {
            let xpGain = Int(amount / 10)
            buddy.addXP(xpGain)
            buddy.lastWaterTime = Date()
            buddyRepo.updateBuddy(buddy)
            updateBuddyMood()
        }

        scheduleNextReminder()

        Task {
            await healthKitRepo.writeWaterIntake(amount: amount * drinkType.hydrationRatio)
        }
    }

    func quickLog1() { logWater(amount: profile?.quickLog1 ?? 250, drinkType: .water) }
    func quickLog2() { logWater(amount: profile?.quickLog2 ?? 500, drinkType: .water) }
    func quickLog3() { logWater(amount: profile?.quickLog3 ?? 350, drinkType: .water) }

    func logCustomAmount() {
        guard let amount = Double(customAmount), amount > 0 else { return }
        logWater(amount: amount, drinkType: .water)
        customAmount = ""
        showCustomInput = false
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return String(localized: "Good Morning") }
        else if hour < 17 { return String(localized: "Good Afternoon") }
        else { return String(localized: "Good Evening") }
    }

    var buddyMessage: String {
        buddy?.mood.message ?? String(localized: "Let's stay hydrated!")
    }

    private func updateProgress() {
        guard let goal = dailyGoal, goal.targetAmount > 0 else { return }
        dailyProgress = min(todayTotal / goal.targetAmount, 1.0)
    }

    private func updateBuddyMood() {
        guard let buddy = buddy else { return }
        let hoursSinceWater: Double
        if let lastWater = buddy.lastWaterTime {
            hoursSinceWater = lastWater.hoursFromNow
        } else {
            hoursSinceWater = 24
        }
        buddy.updateMood(hoursSinceLastWater: hoursSinceWater, dailyProgress: dailyProgress)
        buddyRepo.updateBuddy(buddy)
    }

    private func scheduleNextReminder() {
        guard let buddy = buddy, let profile = profile, profile.reminderEnabled else { return }
        let lastWaterTime = buddy.lastWaterTime ?? Date().addingTimeInterval(-3600)
        reminderEngine.scheduleNextReminder(
            lastWaterTime: lastWaterTime,
            dailyProgress: dailyProgress,
            buddyMood: buddy.mood
        )
    }

    private func fetchProfile(modelContext: ModelContext) -> UserProfile? {
        let descriptor = FetchDescriptor<UserProfile>()
        return try? modelContext.fetch(descriptor).first
    }
}
