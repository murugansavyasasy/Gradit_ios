//
//  RequestStatus.swift
//  Vs_GradItCollege
//
//  Filter / status definitions and display helpers for the venue Request List screen.
//

import UIKit

/// Filters shown on the Request List screen. `apiValue` is the `status` string sent by GetVenueRequestList.
enum RequestStatus: CaseIterable {
    case all
    case pending
    case approved
    case rejected
    case cancelled
    case expired

    var apiValue: String {
        switch self {
        case .all: return "ALL"
        case .pending: return "PENDING"
        case .approved: return "APPROVED"
        case .rejected: return "REJECTED"
        case .cancelled: return "CANCELLED"
        case .expired: return "EXPIRED"
        }
    }

    /// Maps an API `status` value to a filter case (nil for unknown values).
    init?(apiValue: String?) {
        let value = (apiValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let match = RequestStatus.allCases.first(where: { $0 != .all && $0.apiValue == value }) else {
            return nil
        }
        self = match
    }

    var filterTitle: String {
        switch self {
        case .all: return "All"
        case .pending: return "Waiting"
        case .approved: return "Approved"
        case .rejected: return "Rejected"
        case .cancelled: return "Cancelled"
        case .expired: return "Expired"
        }
    }

    /// Badge text used when the API's `statuslabel` is empty.
    var defaultBadgeTitle: String {
        switch self {
        case .all: return "All"
        case .pending: return "Waiting for approval"
        case .approved: return "Approved"
        case .rejected: return "Rejected"
        case .cancelled: return "Cancelled"
        case .expired: return "Expired"
        }
    }

    var emptyTitle: String {
        switch self {
        case .all: return "No requests found"
        case .pending: return "No waiting requests"
        case .approved: return "No approved requests"
        case .rejected: return "No rejected requests"
        case .cancelled: return "No cancelled requests"
        case .expired: return "No expired requests"
        }
    }

    var emptySubtitle: String {
        switch self {
        case .all: return "Your venue booking requests will show here."
        case .pending: return "Requests waiting for admin approval will show here."
        case .approved: return "Requests approved by an admin will show here."
        case .rejected: return "Requests turned down by an admin will show here."
        case .cancelled: return "Requests you cancel will show here."
        case .expired: return "Requests that weren't decided before the event time will show here."
        }
    }

    /// Verb used in the decision line, e.g. "Approved by Joshva (Department Admin), 16 Nov 2026, 4:16 PM".
    var decisionVerb: String? {
        switch self {
        case .approved: return "Approved"
        case .rejected: return "Rejected"
        case .cancelled: return "Cancelled"
        case .all, .pending, .expired: return nil
        }
    }

    var reasonTitle: String? {
        switch self {
        case .rejected: return "Reason for rejection"
        case .cancelled: return "Reason for cancelling"
        case .all, .pending, .approved, .expired: return nil
        }
    }

    var symbolName: String {
        switch self {
        case .all: return "tray"
        case .pending: return "clock"
        case .approved: return "checkmark.circle"
        case .rejected: return "xmark.circle"
        case .cancelled: return "nosign"
        case .expired: return "hourglass"
        }
    }

    // MARK: Colours

    /// Strong colour: badge text, status icon and status message.
    var tintColor: UIColor {
        switch self {
        case .all: return RequestListPalette.slate600
        case .pending: return RequestListPalette.amber700
        case .approved: return RequestListPalette.green700
        case .rejected: return RequestListPalette.red600
        case .cancelled: return RequestListPalette.slate600
        case .expired: return RequestListPalette.slate600
        }
    }

    /// Light background for the status badge and status information container.
    var lightColor: UIColor {
        switch self {
        case .all: return RequestListPalette.slate100
        case .pending: return RequestListPalette.amber50
        case .approved: return RequestListPalette.green50
        case .rejected: return RequestListPalette.red50
        case .cancelled: return RequestListPalette.slate100
        case .expired: return RequestListPalette.slate100
        }
    }

    var borderColor: UIColor {
        switch self {
        case .all: return RequestListPalette.slate200
        case .pending: return RequestListPalette.amber300
        case .approved: return RequestListPalette.green200
        case .rejected: return RequestListPalette.red200
        case .cancelled: return RequestListPalette.slate300
        case .expired: return RequestListPalette.slate300
        }
    }

    /// Count badge colours on the (unselected) filter tabs.
    var countTextColor: UIColor {
        switch self {
        case .all: return RequestListPalette.slate600
        case .pending: return RequestListPalette.amber700
        case .approved: return RequestListPalette.green700
        case .rejected: return RequestListPalette.red600
        case .cancelled: return RequestListPalette.teal700
        case .expired: return RequestListPalette.slate600
        }
    }

    var countBackgroundColor: UIColor {
        switch self {
        case .all: return RequestListPalette.slate100
        case .pending: return RequestListPalette.amber100
        case .approved: return RequestListPalette.green100
        case .rejected: return RequestListPalette.red100
        case .cancelled: return RequestListPalette.teal100
        case .expired: return RequestListPalette.slate200
        }
    }
}

enum RequestListPalette {
    static let slate50 = UIColor(requestHex: 0xF8FAFC)
    static let slate100 = UIColor(requestHex: 0xF1F5F9)
    static let slate200 = UIColor(requestHex: 0xE2E8F0)
    static let slate300 = UIColor(requestHex: 0xCBD5E1)
    static let slate400 = UIColor(requestHex: 0x94A3B8)
    static let slate500 = UIColor(requestHex: 0x64748B)
    static let slate600 = UIColor(requestHex: 0x475569)
    static let slate700 = UIColor(requestHex: 0x334155)
    static let slate900 = UIColor(requestHex: 0x0F172A)
    static let amber50 = UIColor(requestHex: 0xFFFBEB)
    static let amber100 = UIColor(requestHex: 0xFEF3C7)
    static let amber300 = UIColor(requestHex: 0xFCD34D)
    static let amber700 = UIColor(requestHex: 0xB45309)
    static let green50 = UIColor(requestHex: 0xECFDF5)
    static let green100 = UIColor(requestHex: 0xD1FAE5)
    static let green200 = UIColor(requestHex: 0xA7F3D0)
    static let green700 = UIColor(requestHex: 0x047857)
    static let red50 = UIColor(requestHex: 0xFEF2F2)
    static let red100 = UIColor(requestHex: 0xFEE2E2)
    static let red200 = UIColor(requestHex: 0xFECACA)
    static let red600 = UIColor(requestHex: 0xDC2626)
    static let red700 = UIColor(requestHex: 0xBE123C)
    static let green600 = UIColor(requestHex: 0x059669)
    static let green800 = UIColor(requestHex: 0x047A55)
    static let amber600 = UIColor(requestHex: 0xD97706)
    static let teal50 = UIColor(requestHex: 0xE6F4F7)
    static let teal100 = UIColor(requestHex: 0xCCE9EF)
    static let teal700 = UIColor(requestHex: 0x0E6A86)
    /// Fallback venue colour when `venuecolor` is empty or not a valid hex string.
    static let defaultVenue = UIColor(requestHex: 0x2563EB)
}

/// Which list the Request List screen is showing.
enum RequestListMode: CaseIterable {
    /// Requests submitted by the logged-in user (GetVenueRequestList).
    case myRequests
    /// Requests the logged-in user can approve or reject (GetVenueApprovalList).
    case approvals

    var tabTitle: String {
        switch self {
        case .myRequests: return "My Requests"
        case .approvals: return "Approve Venue"
        }
    }

    var tabSymbolName: String {
        switch self {
        case .myRequests: return "person"
        case .approvals: return "checkmark.shield"
        }
    }

    var subtitle: String {
        switch self {
        case .myRequests: return "Your venue booking requests"
        case .approvals: return "Venue booking requests to review"
        }
    }

    var countTextColor: UIColor {
        switch self {
        case .myRequests: return RequestListPalette.slate600
        case .approvals: return .white
        }
    }

    var countBackgroundColor: UIColor {
        switch self {
        case .myRequests: return RequestListPalette.slate200
        case .approvals: return RequestListPalette.amber600
        }
    }
}

// MARK: - Display helpers

extension VenueRequest {

    var requestStatus: RequestStatus? {
        RequestStatus(apiValue: status)
    }

    /// Pending request the logged-in user can still act on (Approve Venue list).
    var needsMyReview: Bool {
        requestStatus == .pending && (canapprove == true || canreject == true)
    }

    /// "Sample Staff 1" → "SS", "VRCR" → "V".
    var requesterInitials: String {
        let words = (requestedby ?? "").split(separator: " ").filter { $0.first?.isLetter == true }
        let initials = words.prefix(2).compactMap { $0.first }.map { String($0).uppercased() }
        return initials.isEmpty ? "?" : initials.joined()
    }

    /// Pending line in the Approve Venue list (the approval list has no `approver` field).
    var reviewWaitingText: String {
        if needsMyReview { return "Waiting for your review" }
        return needscollegeadmin == true ? "Waiting for College Admin" : "Waiting for Department Admin or College Admin"
    }

    /// `venuecolor` as a UIColor, or the default colour when empty/invalid.
    var venueDisplayColor: UIColor {
        guard let hex = venuecolor.nonEmpty, hex.hasPrefix("#") || hex.count == 6,
              let color = UIColor(hex: hex) else {
            return RequestListPalette.defaultVenue
        }
        return color
    }

    /// "Approved by Joshva (Department Admin), 16 Nov 2026, 4:16 PM" — only the parts that are available.
    var decisionText: String? {
        if requestStatus == .expired {
            return "No decision was made before the event time."
        }
        guard let verb = requestStatus?.decisionVerb else { return nil }
        let name = decidedby.nonEmpty
        let role = decidedbyrole.nonEmpty
        let date = decidedon.nonEmpty

        var text: String
        if let name = name {
            text = "\(verb) by \(name)"
            if let role = role { text += " (\(role))" }
            if let date = date { text += ", \(date)" }
        } else if let role = role {
            text = "\(verb) by \(role)"
            if let date = date { text += ", \(date)" }
        } else if let date = date {
            text = "\(verb) on \(date)"
        } else {
            return nil
        }
        return text
    }
}

extension Optional where Wrapped == String {
    /// The trimmed string, or nil when it's nil/blank.
    var nonEmpty: String? {
        guard let value = self?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }
}

fileprivate extension UIColor {
    convenience init(requestHex hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}
