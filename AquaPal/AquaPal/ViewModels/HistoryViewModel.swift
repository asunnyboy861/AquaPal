import SwiftData
import Foundation

@MainActor
@Observable
class HistoryViewModel {
    var weekLogs: [WaterLog] = []
    var weekGoals: [DailyGoal] = []
    var selectedPeriod: Period = .week
    var drinkBreakdown: [DrinkType: Double] = [:]

    enum Period: String, CaseIterable {
        case day = "Day"
        case week = "Week"
        case month = "Month"
    }

    private let waterLogRepo: WaterLogRepository
    private let goalRepo: GoalRepository

    init(modelContext: ModelContext) {
        self.waterLogRepo = WaterLogRepository(modelContext: modelContext)
        self.goalRepo = GoalRepository(modelContext: modelContext)
    }

    func load() {
        fetchWeekData()
    }

    func fetchWeekData() {
        weekLogs = waterLogRepo.fetchWeek()
        weekGoals = goalRepo.fetchWeekGoals()
        calculateDrinkBreakdown()
    }

    var averageDaily: Double {
        guard !weekGoals.isEmpty else { return 0 }
        return weekGoals.reduce(0) { $0 + $1.consumedAmount } / Double(weekGoals.count)
    }

    var bestDay: Double {
        weekGoals.map(\.consumedAmount).max() ?? 0
    }

    var currentStreak: Int {
        var streak = 0
        let sortedGoals = weekGoals.sorted { $0.date > $1.date }
        for goal in sortedGoals {
            if goal.isCompleted {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }

    var totalDays: Int {
        weekGoals.count
    }

    private func calculateDrinkBreakdown() {
        var breakdown: [DrinkType: Double] = [:]
        for log in weekLogs {
            let type = log.drinkType
            breakdown[type, default: 0] += log.effectiveHydration
        }
        drinkBreakdown = breakdown
    }

    func dailyTotal(for date: Date) -> Double {
        let logs = waterLogRepo.fetchForDate(date)
        return logs.reduce(0) { $0 + $1.effectiveHydration }
    }
}
