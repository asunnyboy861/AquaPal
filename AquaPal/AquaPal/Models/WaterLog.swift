import SwiftData
import Foundation

@Model
class WaterLog {
    var id: UUID = UUID()
    var amount: Double = 0
    var drinkTypeRaw: String = DrinkType.water.rawValue
    var timestamp: Date = Date()
    var hydrationRatio: Double = 1.0

    var drinkType: DrinkType {
        get { DrinkType(rawValue: drinkTypeRaw) ?? .water }
        set { drinkTypeRaw = newValue.rawValue }
    }

    var effectiveHydration: Double {
        amount * hydrationRatio
    }

    init(amount: Double, drinkType: DrinkType) {
        self.id = UUID()
        self.amount = amount
        self.drinkTypeRaw = drinkType.rawValue
        self.timestamp = Date()
        self.hydrationRatio = drinkType.hydrationRatio
    }
}
