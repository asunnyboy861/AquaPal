import SwiftData
import Foundation

@MainActor
class WaterLogRepository {
    let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func create(amount: Double, drinkType: DrinkType) -> WaterLog {
        let log = WaterLog(amount: amount, drinkType: drinkType)
        modelContext.insert(log)
        try? modelContext.save()
        return log
    }

    func fetchToday() -> [WaterLog] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = #Predicate<WaterLog> { $0.timestamp >= startOfDay }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func fetchForDate(_ date: Date) -> [WaterLog] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return [] }
        let predicate = #Predicate<WaterLog> { $0.timestamp >= startOfDay && $0.timestamp < endOfDay }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func fetchWeek() -> [WaterLog] {
        let calendar = Calendar.current
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) else { return [] }
        let predicate = #Predicate<WaterLog> { $0.timestamp >= weekAgo }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func fetchMonth() -> [WaterLog] {
        let calendar = Calendar.current
        guard let monthAgo = calendar.date(byAdding: .month, value: -1, to: Date()) else { return [] }
        let predicate = #Predicate<WaterLog> { $0.timestamp >= monthAgo }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func todayTotal() -> Double {
        fetchToday().reduce(0) { $0 + $1.effectiveHydration }
    }

    func delete(_ log: WaterLog) {
        modelContext.delete(log)
        try? modelContext.save()
    }
}
