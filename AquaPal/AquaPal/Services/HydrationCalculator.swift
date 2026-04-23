import Foundation

struct HydrationCalculator {
    static func calculateDailyTarget(
        weightKg: Double,
        isMale: Bool,
        activityLevel: UserProfile.ActivityLevel,
        weatherTemp: Double? = nil
    ) -> Double {
        var baseAmount = weightKg * (isMale ? 35 : 30)

        switch activityLevel {
        case .sedentary: baseAmount *= 1.0
        case .light: baseAmount *= 1.1
        case .moderate: baseAmount *= 1.3
        case .active: baseAmount *= 1.5
        case .veryActive: baseAmount *= 1.7
        }

        if let temp = weatherTemp {
            if temp > 35 { baseAmount *= 1.3 }
            else if temp > 30 { baseAmount *= 1.2 }
            else if temp > 25 { baseAmount *= 1.1 }
        }

        return min(max(baseAmount, 1500), 4500)
    }
}
