import Foundation

extension Double {
    var formattedMAD: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = " "
        formatter.decimalSeparator = ","
        let number = NSNumber(value: self)
        let formatted = formatter.string(from: number) ?? String(format: "%.2f", self)
        return "\(formatted) \(AppConstants.currencyCode)"
    }
}

extension String {
    /// Masks sensitive account numbers, keeping only the last 4 digits visible.
    var maskedAccountNumber: String {
        let cleaned = self.replacingOccurrences(of: " ", with: "")
        guard cleaned.count > 4 else { return self }
        let suffix = cleaned.suffix(4)
        return "•••• •••• •••• \(suffix)"
    }
}

extension Date {
    var formattedShortDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }

    var formattedDateTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}
