//
//  TimetableStyle.swift
//  Vs_GradItCollege
//
//  Shared colors, day list and formatting helpers for the Student Timetable screen.
//

import UIKit

// MARK: - Day

struct TimetableDay {
    let id: Int
    let shortName: String
    let fullName: String

    /// Monday (1) to Sunday (7) — `id` is sent to the API as the day id.
    static let allDays: [TimetableDay] = [
        TimetableDay(id: 1, shortName: "Mon", fullName: "Monday"),
        TimetableDay(id: 2, shortName: "Tue", fullName: "Tuesday"),
        TimetableDay(id: 3, shortName: "Wed", fullName: "Wednesday"),
        TimetableDay(id: 4, shortName: "Thu", fullName: "Thursday"),
        TimetableDay(id: 5, shortName: "Fri", fullName: "Friday"),
        TimetableDay(id: 6, shortName: "Sat", fullName: "Saturday"),
        TimetableDay(id: 7, shortName: "Sun", fullName: "Sunday")
    ]
}

// MARK: - Slot Helpers

extension StudentTimetable {

    /// `hour_type == "2"` is a break, everything else is rendered as a period (`"1"`).
    var isBreak: Bool {
        hour_type?.trimmingCharacters(in: .whitespaces) == "2"
    }

    var timeRangeText: String {
        let start = TimetableFormatter.displayTime(start_time)
        let end = TimetableFormatter.displayTime(end_time)
        return [start, end].filter { !$0.isEmpty }.joined(separator: " – ")
    }
}

// MARK: - Colors

enum TimetableColor {
    static let primary = UIColor(red: 0.247, green: 0.294, blue: 0.820, alpha: 1)        // #3F4BD1
    static let textDark = UIColor(red: 0.110, green: 0.114, blue: 0.157, alpha: 1)       // #1C1D28
    static let textGray = UIColor(red: 0.392, green: 0.408, blue: 0.459, alpha: 1)       // #646875
    static let border = UIColor(red: 0.886, green: 0.894, blue: 0.925, alpha: 1)         // #E2E4EC
    static let background = UIColor(red: 0.953, green: 0.957, blue: 0.976, alpha: 1)     // #F3F4F9
    static let breakBackground = UIColor(red: 0.992, green: 0.945, blue: 0.863, alpha: 1) // #FDF1DC
    static let breakBorder = UIColor(red: 0.765, green: 0.494, blue: 0.157, alpha: 1)    // #C37E28
    static let breakText = UIColor(red: 0.420, green: 0.247, blue: 0.039, alpha: 1)      // #6B3F0A
}

// MARK: - Formatting

enum TimetableFormatter {

    private static let inputFormats = ["hh:mm a", "h:mm a", "HH:mm:ss", "HH:mm"]

    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    /// Normalises API times ("09:00 AM", "09:00:00", "09:00") to "09:00 AM".
    /// Unknown formats are returned as received.
    static func displayTime(_ value: String?) -> String {
        guard let raw = value?.trimmingCharacters(in: .whitespaces), !raw.isEmpty else { return "" }
        for format in inputFormats {
            formatter.dateFormat = format
            if let date = formatter.date(from: raw) {
                formatter.dateFormat = "hh:mm a"
                return formatter.string(from: date)
            }
        }
        return raw
    }

    /// A purely numeric duration is treated as minutes ("60" → "1h", "90" → "1h 30m").
    /// Any other value (e.g. "1h") is shown as received.
    static func displayDuration(_ value: String?) -> String {
        guard let raw = value?.trimmingCharacters(in: .whitespaces), !raw.isEmpty else { return "" }
        guard let minutes = Int(raw) else { return raw }
        let hours = minutes / 60
        let remaining = minutes % 60
        switch (hours, remaining) {
        case (0, _): return "\(remaining)m"
        case (_, 0): return "\(hours)h"
        default: return "\(hours)h \(remaining)m"
        }
    }

    /// Text with letter spacing, used for the small uppercase captions.
    static func kerned(_ text: String, kern: CGFloat = 1.2) -> NSAttributedString {
        NSAttributedString(string: text, attributes: [.kern: kern])
    }
}

extension String {
    /// Returns nil for empty / whitespace-only strings.
    var timetableNonEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
