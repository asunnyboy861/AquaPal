import SwiftData
import Foundation

@MainActor
class GoalRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchOrCreate(targetAmount: Double = 2500) -> DailyGoal {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = #Predicate<DailyGoal> { $0.date >= startOfDay }
        let descriptor = FetchDescriptor(predicate: predicate)
        if let goal = try? modelContext.fetch(descriptor).first {
            return goal
        }
        let goal = DailyGoal(targetAmount: targetAmount)
        modelContext.insert(goal)
        try? modelContext.save()
        return goal
    }

    func updateGoal(_ goal: DailyGoal, consumedAmount: Double) {
        goal.consumedAmount = consumedAmount
        goal.isCompleted = consumedAmount >= goal.targetAmount
        try? modelContext.save()
    }

    func fetchWeekGoals() -> [DailyGoal] {
        let calendar = Calendar.current
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) else { return [] }
        let predicate = #Predicate<DailyGoal> { $0.date >= weekAgo }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.date, order: .forward)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}
