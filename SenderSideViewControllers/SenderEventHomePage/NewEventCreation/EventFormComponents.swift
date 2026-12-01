//
//  EventFormComponents.swift
//  Vs_GradItCollege
//
//  Shared styling and reusable views for the New Event creation screen.
//

import UIKit

// MARK: - Palette

/// Colors used by the New Event form (matches the design's slate / purple / emerald scale).
enum EventFormPalette {
    static let slate50 = UIColor(eventHex: 0xF8FAFC)
    static let slate100 = UIColor(eventHex: 0xF1F5F9)
    static let slate200 = UIColor(eventHex: 0xE2E8F0)
    static let slate300 = UIColor(eventHex: 0xCBD5E1)
    static let slate400 = UIColor(eventHex: 0x94A3B8)
    static let slate500 = UIColor(eventHex: 0x64748B)
    static let slate600 = UIColor(eventHex: 0x475569)
    static let slate700 = UIColor(eventHex: 0x334155)
    static let slate800 = UIColor(eventHex: 0x1E293B)
    static let slate900 = UIColor(eventHex: 0x0F172A)
    static let purple50 = UIColor(eventHex: 0xFAF5FF)
    static let purple100 = UIColor(eventHex: 0xF3E8FF)
    static let purple600 = UIColor(eventHex: 0x9333EA)
    static let purple700 = UIColor(eventHex: 0x7E22CE)
    static let purple900 = UIColor(eventHex: 0x581C87)
    static let rose500 = UIColor(eventHex: 0xF43F5E)
    static let rose600 = UIColor(eventHex: 0xE11D48)
    static let amber300 = UIColor(eventHex: 0xFCD34D)
    static let amber800 = UIColor(eventHex: 0x92400E)
    static let amber100 = UIColor(eventHex: 0xFEF3C7)
    static let amber700 = UIColor(eventHex: 0xB45309)
    static let rose50 = UIColor(eventHex: 0xFFF1F2)
    static let rose100 = UIColor(eventHex: 0xFFE4E6)
    static let rose700 = UIColor(eventHex: 0xBE123C)
    static let emerald100 = UIColor(eventHex: 0xD1FAE5)
    static let emerald600 = UIColor(eventHex: 0x059669)
    static let amber50 = UIColor(eventHex: 0xFFFBEB)
    static let amber600 = UIColor(eventHex: 0xD97706)
    static let emerald500 = UIColor(eventHex: 0x10B981)
}

extension UIImage {
    /// Venue / location icon ("location 1" asset), rendered as a template so it follows `tintColor`.
    static var venueLocationIcon: UIImage? {
        UIImage(named: "location 1")?.withRenderingMode(.alwaysTemplate)
    }
}

fileprivate extension UIColor {
    convenience init(eventHex hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

// MARK: - Labels

extension UILabel {

    /// Uppercase, tracked section title with an optional red asterisk (e.g. "TITLE *").
    func setEventFieldTitle(_ title: String, isRequired: Bool = false) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .bold),
            .foregroundColor: EventFormPalette.slate700,
            .kern: 0.6
        ]
        let text = NSMutableAttributedString(string: title.uppercased(), attributes: attributes)
        if isRequired {
            var asteriskAttributes = attributes
            asteriskAttributes[.foregroundColor] = EventFormPalette.rose500
            text.append(NSAttributedString(string: " *", attributes: asteriskAttributes))
        }
        attributedText = text
    }
}

// MARK: - Chip button

/// Small tappable chip used for suggestions, quick venues and time presets.
final class EventChipButton: UIButton {

    enum Style {
        /// Fully rounded chip (description suggestions).
        case capsule
        /// Rounded rectangle with a border (venue quick tags).
        case tag
        /// Slightly rounded, smaller text (time presets).
        case preset
    }

    init(title: String, style: Style) {
        super.init(frame: .zero)

        var config = UIButton.Configuration.plain()
        config.contentInsets = NSDirectionalEdgeInsets(top: 2, leading: 8, bottom: 2, trailing: 8)
        config.background.backgroundColor = EventFormPalette.slate100
        config.baseForegroundColor = EventFormPalette.slate600

        let fontSize: CGFloat
        switch style {
        case .capsule:
            fontSize = 11
            config.cornerStyle = .capsule
        case .tag:
            fontSize = 11
            config.background.cornerRadius = 8
            config.background.strokeColor = EventFormPalette.slate200
            config.background.strokeWidth = 1
        case .preset:
            fontSize = 10
            config.background.cornerRadius = 4
        }
        if style != .capsule {
            config.cornerStyle = .fixed
        }

        var attributedTitle = AttributedString(title)
        attributedTitle.font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        config.attributedTitle = attributedTitle
        configuration = config

        // Purple tint while pressed (equivalent of the design's hover state).
        configurationUpdateHandler = { button in
            guard var config = button.configuration else { return }
            let isActive = button.isHighlighted
            config.background.backgroundColor = isActive ? EventFormPalette.purple50 : EventFormPalette.slate100
            config.baseForegroundColor = isActive ? EventFormPalette.purple700 : EventFormPalette.slate600
            button.configuration = config
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Wrapping chip row

/// Lays out its items left-to-right and wraps onto new lines when the width runs out.
/// Each row's items are vertically centered. Height is exposed through `intrinsicContentSize`,
/// so it sizes itself correctly inside stack views on every screen width.
final class EventChipFlowView: UIView {

    var horizontalSpacing: CGFloat = 6
    var verticalSpacing: CGFloat = 6

    private var items: [UIView] = []
    private var lastLayoutHeight: CGFloat = 0

    /// Replaces the current items. An optional leading caption (e.g. "Suggestions:") is placed first.
    func setItems(_ views: [UIView], leadingCaption: String? = nil, uppercaseCaption: Bool = false) {
        items.forEach { $0.removeFromSuperview() }

        var allItems: [UIView] = []
        if let leadingCaption = leadingCaption {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 10, weight: uppercaseCaption ? .bold : .semibold)
            label.textColor = EventFormPalette.slate400
            label.attributedText = NSAttributedString(
                string: uppercaseCaption ? leadingCaption.uppercased() : leadingCaption,
                attributes: [.kern: uppercaseCaption ? 0.5 : 0]
            )
            allItems.append(label)
        }
        allItems.append(contentsOf: views)

        items = allItems
        items.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = true
            addSubview($0)
        }
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let height = arrangeItems(forWidth: bounds.width, applyFrames: true)
        if height != lastLayoutHeight {
            lastLayoutHeight = height
            invalidateIntrinsicContentSize()
        }
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: arrangeItems(forWidth: bounds.width, applyFrames: false))
    }

    /// Computes (and optionally applies) item frames, returning the total height needed.
    @discardableResult
    private func arrangeItems(forWidth width: CGFloat, applyFrames: Bool) -> CGFloat {
        guard !items.isEmpty else { return 0 }
        let maxWidth = width > 0 ? width : .greatestFiniteMagnitude

        // Group items into rows.
        var rows: [[(view: UIView, size: CGSize)]] = [[]]
        var rowWidth: CGFloat = 0
        for item in items {
            var size = item.sizeThatFits(CGSize(width: maxWidth, height: .greatestFiniteMagnitude))
            size.width = min(ceil(size.width), maxWidth)
            size.height = ceil(size.height)
            let needed = rows[rows.count - 1].isEmpty ? size.width : rowWidth + horizontalSpacing + size.width
            if needed > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([(item, size)])
                rowWidth = size.width
            } else {
                rows[rows.count - 1].append((item, size))
                rowWidth = needed
            }
        }

        // Place rows, centering items vertically inside each row.
        var y: CGFloat = 0
        for (index, row) in rows.enumerated() {
            let rowHeight = row.map { $0.size.height }.max() ?? 0
            if applyFrames {
                var x: CGFloat = 0
                for entry in row {
                    entry.view.frame = CGRect(x: x,
                                              y: y + (rowHeight - entry.size.height) / 2,
                                              width: entry.size.width,
                                              height: entry.size.height)
                    x += entry.size.width + horizontalSpacing
                }
            }
            y += rowHeight
            if index < rows.count - 1 { y += verticalSpacing }
        }
        return y
    }
}

// MARK: - Venue option

/// A venue from the `GetVenueList` API, as used by the New Event form.
struct EventVenueOption: Equatable {
    let id: Int?
    /// Short label used on the Quick chips (`venuename`).
    let shortName: String
    /// Full label shown in the dropdown and in the venue field (`displayname`).
    let displayName: String
}

extension EventVenueOption {
    /// Returns nil when the venue has neither a display name nor a venue name.
    init?(venue: VenueData) {
        let venueName = (venue.venuename ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = (venue.displayname ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !venueName.isEmpty || !displayName.isEmpty else { return nil }
        self.id = venue.venueid
        self.shortName = venueName.isEmpty ? displayName : venueName
        self.displayName = displayName.isEmpty ? venueName : displayName
    }
}

// MARK: - Dashed border container

/// Rounded view with a dashed outline (used for the "no venue" empty state).
final class EventDashedBorderView: UIView {

    @IBInspectable var dashColor: UIColor = .lightGray {
        didSet { borderLayer.strokeColor = dashColor.cgColor }
    }

    @IBInspectable var cornerRadius: CGFloat = 12 {
        didSet {
            layer.cornerRadius = cornerRadius
            setNeedsLayout()
        }
    }

    @IBInspectable var borderLineWidth: CGFloat = 1 {
        didSet {
            borderLayer.lineWidth = borderLineWidth
            setNeedsLayout()
        }
    }

    private let borderLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        layer.cornerRadius = cornerRadius
        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.strokeColor = dashColor.cgColor
        borderLayer.lineWidth = borderLineWidth
        borderLayer.lineDashPattern = [5, 3]
        layer.addSublayer(borderLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        borderLayer.frame = bounds
        let inset = borderLineWidth / 2
        borderLayer.path = UIBezierPath(roundedRect: bounds.insetBy(dx: inset, dy: inset),
                                        cornerRadius: max(0, cornerRadius - inset)).cgPath
    }
}
