import SwiftData
import Foundation

@Model
class DailyGoal {
    var id: UUID = UUID()
    var date: Date = Date()
    var targetAmount: Double = 2500
    var consumedAmount: Double = 0
    var isCompleted: Bool = false

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(consumedAmount / targetAmount, 1.0)
    }

    var remainingAmount: Double {
        max(targetAmount - consumedAmount, 0)
    }

    init(targetAmount: Double) {
        self.id = UUID()
        self.date = Date()
        self.targetAmount = targetAmount
        self.consumedAmount = 0
        self.isCompleted = false
    }
}
