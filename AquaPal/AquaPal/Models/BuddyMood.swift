import Foundation

enum BuddyMood: String, Codable {
    case ecstatic = "Ecstatic"
    case happy = "Happy"
    case content = "Content"
    case worried = "Worried"
    case thirsty = "Thirsty"

    var emoji: String {
        switch self {
        case .ecstatic: return "\u{1F929}"
        case .happy: return "\u{1F60A}"
        case .content: return "\u{1F60C}"
        case .worried: return "\u{1F61F}"
        case .thirsty: return "\u{1F975}"
        }
    }

    var message: String {
        switch self {
        case .ecstatic: return String(localized: "I'm so happy! You crushed your goal!")
        case .happy: return String(localized: "Great job! Keep drinking water!")
        case .content: return String(localized: "Doing okay, but I could use more water.")
        case .worried: return String(localized: "I'm a bit worried... please drink some water.")
        case .thirsty: return String(localized: "I'm so thirsty! Please drink water soon!")
        }
    }
}
