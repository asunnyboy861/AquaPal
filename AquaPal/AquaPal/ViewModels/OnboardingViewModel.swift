import SwiftData
import Foundation

@MainActor
@Observable
class OnboardingViewModel {
    var step = 0
    var weightText: String = "70"
    var isMale: Bool = true
    var activityLevel: UserProfile.ActivityLevel = .moderate
    var buddyName: String = "AquaPal"
    var reminderEnabled: Bool = true
    var reminderStartHour: Int = 7
    var reminderEndHour: Int = 21
    var healthKitAuthorized: Bool = false

    private var modelContext: ModelContext
    private let healthKitRepo = HealthKitRepository()
    private let notificationService = NotificationService()

    let totalSteps = 4

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    var calculatedTarget: Double {
        guard let weight = Double(weightText) else { return 2500 }
        return HydrationCalculator.calculateDailyTarget(
            weightKg: weight,
            isMale: isMale,
            activityLevel: activityLevel
        )
    }

    func nextStep() {
        if step < totalSteps - 1 {
            step += 1
        }
    }

    func previousStep() {
        if step > 0 {
            step -= 1
        }
    }

    func completeOnboarding() {
        let profile = UserProfile()
        profile.weightKg = Double(weightText) ?? 70
        profile.isMale = isMale
        profile.activityLevelRaw = activityLevel.rawValue
        profile.dailyTarget = calculatedTarget
        profile.reminderEnabled = reminderEnabled
        profile.reminderStartHour = reminderStartHour
        profile.reminderEndHour = reminderEndHour
        profile.isOnboarded = true
        modelContext.insert(profile)

        let buddy = AquaBuddy(name: buddyName)
        modelContext.insert(buddy)

        let goal = DailyGoal(targetAmount: calculatedTarget)
        modelContext.insert(goal)

        try? modelContext.save()
    }

    func requestHealthKit() async -> Bool {
        healthKitAuthorized = await healthKitRepo.requestAuthorization()
        return healthKitAuthorized
    }

    func requestNotifications() async -> Bool {
        await notificationService.requestAuthorization()
    }
}
