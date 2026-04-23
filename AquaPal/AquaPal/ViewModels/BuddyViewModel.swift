import SwiftData
import Foundation

@MainActor
@Observable
class BuddyViewModel {
    var buddy: AquaBuddy?

    private let buddyRepo: BuddyRepository

    init(modelContext: ModelContext) {
        self.buddyRepo = BuddyRepository(modelContext: modelContext)
    }

    func load() {
        buddy = buddyRepo.fetchOrCreate()
    }

    func renameBuddy(_ newName: String) {
        guard let buddy = buddy, !newName.isEmpty else { return }
        buddy.name = newName
        buddyRepo.updateBuddy(buddy)
    }

    var nextEvolutionLevel: Int {
        switch buddy?.appearance {
        case .baby: return 10
        case .child: return 20
        case .teen: return 30
        case .adult: return 40
        case .legendary: return 50
        case nil: return 10
        }
    }

    var nextEvolutionName: String {
        switch buddy?.appearance {
        case .baby: return BuddyAppearance.child.displayName
        case .child: return BuddyAppearance.teen.displayName
        case .teen: return BuddyAppearance.adult.displayName
        case .adult: return BuddyAppearance.legendary.displayName
        case .legendary: return String(localized: "Max Level")
        case nil: return BuddyAppearance.child.displayName
        }
    }
}
