import Foundation

enum BuddyAppearance: String, Codable, CaseIterable {
    case baby = "Baby"
    case child = "Child"
    case teen = "Teen"
    case adult = "Adult"
    case legendary = "Legendary"

    var minLevel: Int {
        switch self {
        case .baby: return 1
        case .child: return 10
        case .teen: return 20
        case .adult: return 30
        case .legendary: return 40
        }
    }

    var displayName: String {
        switch self {
        case .baby: return String(localized: "Water Drop")
        case .child: return String(localized: "Water Spirit")
        case .teen: return String(localized: "Aqua Guardian")
        case .adult: return String(localized: "Tide Master")
        case .legendary: return String(localized: "Ocean Legend")
        }
    }

    var iconName: String {
        switch self {
        case .baby: return "drop.fill"
        case .child: return "water.waves"
        case .teen: return "figure.water.fitness"
        case .adult: return "shield.fill"
        case .legendary: return "star.circle.fill"
        }
    }
}
