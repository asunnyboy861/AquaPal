import Foundation

enum DrinkType: String, Codable, CaseIterable {
    case water = "Water"
    case sparklingWater = "Sparkling Water"
    case tea = "Tea"
    case herbalTea = "Herbal Tea"
    case coffee = "Coffee"
    case milk = "Milk"
    case juice = "Juice"
    case smoothie = "Smoothie"
    case coconutWater = "Coconut Water"
    case sportsDrink = "Sports Drink"
    case lemonWater = "Lemon Water"
    case soup = "Soup"

    var hydrationRatio: Double {
        switch self {
        case .water: return 1.0
        case .sparklingWater: return 1.0
        case .tea: return 0.9
        case .herbalTea: return 0.95
        case .coffee: return 0.6
        case .milk: return 0.85
        case .juice: return 0.8
        case .smoothie: return 0.75
        case .coconutWater: return 0.95
        case .sportsDrink: return 0.9
        case .lemonWater: return 0.95
        case .soup: return 0.8
        }
    }

    var iconName: String {
        switch self {
        case .water: return "drop.fill"
        case .sparklingWater: return "sparkles"
        case .tea: return "mug.fill"
        case .herbalTea: return "leaf.fill"
        case .coffee: return "cup.and.saucer.fill"
        case .milk: return "glass.fill"
        case .juice: return "orange.fill"
        case .smoothie: return "blender"
        case .coconutWater: return "circle.fill"
        case .sportsDrink: return "bolt.fill"
        case .lemonWater: return "lemon.fill"
        case .soup: return "bowl.fill"
        }
    }

    var isPremium: Bool {
        switch self {
        case .water, .coffee, .tea: return false
        default: return true
        }
    }
}
