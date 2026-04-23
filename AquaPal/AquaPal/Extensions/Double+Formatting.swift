import Foundation

extension Double {
    var mlString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return "\(formatter.string(from: NSNumber(value: self)) ?? "0") ml"
    }

    var ozString: String {
        let oz = self / 29.5735
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 1
        return "\(formatter.string(from: NSNumber(value: oz)) ?? "0") oz"
    }

    func volumeString(useOunces: Bool) -> String {
        useOunces ? ozString : mlString
    }

    var percentageString: String {
        let pct = Int((self * 100).rounded())
        return "\(pct)%"
    }
}
