import SwiftData
import Foundation

@MainActor
class BuddyRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchOrCreate() -> AquaBuddy {
        let descriptor = FetchDescriptor<AquaBuddy>(sortBy: [SortDescriptor(\.createdAt, order: .forward)])
        if let buddy = try? modelContext.fetch(descriptor).first {
            return buddy
        }
        let buddy = AquaBuddy(name: "AquaPal")
        modelContext.insert(buddy)
        try? modelContext.save()
        return buddy
    }

    func updateBuddy(_ buddy: AquaBuddy) {
        try? modelContext.save()
    }
}
