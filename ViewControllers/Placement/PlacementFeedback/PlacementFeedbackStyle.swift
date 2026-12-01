//
//  PlacementFeedbackStyle.swift
//  Vs_GradItCollege
//
//  Colours and date formatting shared by the Placement Feedback list, cell and create sheet.
//

import UIKit

enum PlacementFeedbackPalette {
    static let navy = UIColor(feedbackHex: 0x17213A)
    static let headerAccent = UIColor(feedbackHex: 0x4C7FE0)
    static let indigo = UIColor(feedbackHex: 0x2E3A8C)
    static let indigo50 = UIColor(feedbackHex: 0xEEF1FB)
    static let screenBackground = UIColor(feedbackHex: 0xF1F1F3)
    static let textPrimary = UIColor(feedbackHex: 0x111827)
    static let textBody = UIColor(feedbackHex: 0x374151)
    static let textMuted = UIColor(feedbackHex: 0x6B7280)
    static let divider = UIColor(feedbackHex: 0xE5E7EB)
    static let green50 = UIColor(feedbackHex: 0xE3F4E8)
    static let green700 = UIColor(feedbackHex: 0x2E7D4F)
    static let orange50 = UIColor(feedbackHex: 0xFCEDE6)
    static let orange700 = UIColor(feedbackHex: 0xC0502D)
    static let inputBackground = UIColor(feedbackHex: 0xF5F6F8)
    static let inputBorder = UIColor(feedbackHex: 0xD5D9E0)
    static let closeBackground = UIColor(feedbackHex: 0xEFEFF1)
}

fileprivate extension UIColor {
    convenience init(feedbackHex hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

enum PlacementFeedbackDate {

    private static let isoWithFraction: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let isoPlain: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "h:mm a"
        return formatter
    }()

    private static func parse(_ value: String?) -> Date? {
        guard let value = value else { return nil }
        return isoWithFraction.date(from: value) ?? isoPlain.date(from: value)
    }

    /// "2026-11-20T10:15:30.000Z" → "20/11/2026" (device time zone).
    static func displayDate(_ value: String?) -> String {
        guard let date = parse(value) else { return "" }
        return dateFormatter.string(from: date)
    }

    /// "2026-11-23T11:02:10.000Z" → "23/11/2026 · 4:32 PM" (device time zone).
    static func displayDateTime(_ value: String?) -> String {
        guard let date = parse(value) else { return "" }
        return "\(dateFormatter.string(from: date)) · \(timeFormatter.string(from: date))"
    }
}
