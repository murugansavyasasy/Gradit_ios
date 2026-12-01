//
//  CustomizeResumeViews.swift
//  Vs_GradItCollege
//

import UIKit

// MARK: - Palette used by the Customize Your Resume screen

enum ResumeColor {
    static let accent = UIColor(named: "IndigoColour") ?? UIColor(red: 0.32, green: 0.27, blue: 0.90, alpha: 1)
    static let tint = accent.withAlphaComponent(0.08)
    static let text2 = UIColor(red: 0.227, green: 0.227, blue: 0.251, alpha: 1)       // #3A3A40
    static let muted = UIColor(red: 0.420, green: 0.420, blue: 0.451, alpha: 1)       // #6B6B73
    static let muted2 = UIColor(red: 0.369, green: 0.369, blue: 0.400, alpha: 1)      // #5E5E66
    static let line = UIColor(red: 0.925, green: 0.925, blue: 0.941, alpha: 1)        // #ECECF0
    static let lineSoft = UIColor(red: 0.941, green: 0.941, blue: 0.953, alpha: 1)    // #F0F0F3
    static let fieldLine = UIColor(red: 0.851, green: 0.851, blue: 0.878, alpha: 1)   // #D9D9E0
    static let ok = UIColor(red: 0.118, green: 0.482, blue: 0.220, alpha: 1)          // #1E7B38
    static let okBg = UIColor(red: 0.906, green: 0.965, blue: 0.925, alpha: 1)        // #E7F6EC
    static let offBg = UIColor(red: 0.949, green: 0.949, blue: 0.961, alpha: 1)      // #F2F2F5
    static let panelBg = UIColor(red: 0.969, green: 0.969, blue: 0.980, alpha: 1)     // #F7F7FA
    static let entryBg = UIColor(red: 0.988, green: 0.988, blue: 0.992, alpha: 1)     // #FCFCFD
    static let hiddenTitle = UIColor(red: 0.557, green: 0.557, blue: 0.576, alpha: 1) // #8E8E93
}

// MARK: - Card background spanning several table rows

/// Draws the rounded, bordered card of a section. A section is made of several
/// table view rows, so each row draws only its part of the card (top / middle / bottom).
class ResumeCardView: UIView {

    enum Position {
        case single, top, middle, bottom
    }

    var position: Position = .single {
        didSet { setNeedsLayout() }
    }

    var cornerRadius: CGFloat = 16 {
        didSet { setNeedsLayout() }
    }

    var borderColor: UIColor = ResumeColor.line {
        didSet { borderLayer.strokeColor = borderColor.cgColor }
    }

    private let borderLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .white
        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.strokeColor = borderColor.cgColor
        borderLayer.lineWidth = 1
        layer.addSublayer(borderLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        // Round only the corners that belong to this part of the card
        layer.cornerRadius = cornerRadius
        switch position {
        case .single: layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        case .top: layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        case .middle: layer.maskedCorners = []
        case .bottom: layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        }

        borderLayer.frame = bounds
        borderLayer.path = borderPath().cgPath
    }

    private func borderPath() -> UIBezierPath {
        let r = cornerRadius
        let minX = bounds.minX + 0.5, maxX = bounds.maxX - 0.5
        let minY = bounds.minY + 0.5, maxY = bounds.maxY - 0.5
        let path = UIBezierPath()

        switch position {
        case .single:
            return UIBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: r)
        case .top:
            // Open at the bottom so it joins the next row
            path.move(to: CGPoint(x: minX, y: bounds.maxY))
            path.addLine(to: CGPoint(x: minX, y: minY + r))
            path.addArc(withCenter: CGPoint(x: minX + r, y: minY + r), radius: r, startAngle: .pi, endAngle: .pi * 1.5, clockwise: true)
            path.addLine(to: CGPoint(x: maxX - r, y: minY))
            path.addArc(withCenter: CGPoint(x: maxX - r, y: minY + r), radius: r, startAngle: .pi * 1.5, endAngle: 0, clockwise: true)
            path.addLine(to: CGPoint(x: maxX, y: bounds.maxY))
        case .middle:
            path.move(to: CGPoint(x: minX, y: bounds.minY))
            path.addLine(to: CGPoint(x: minX, y: bounds.maxY))
            path.move(to: CGPoint(x: maxX, y: bounds.minY))
            path.addLine(to: CGPoint(x: maxX, y: bounds.maxY))
        case .bottom:
            // Open at the top so it joins the previous row
            path.move(to: CGPoint(x: minX, y: bounds.minY))
            path.addLine(to: CGPoint(x: minX, y: maxY - r))
            path.addArc(withCenter: CGPoint(x: minX + r, y: maxY - r), radius: r, startAngle: .pi, endAngle: .pi / 2, clockwise: false)
            path.addLine(to: CGPoint(x: maxX - r, y: maxY))
            path.addArc(withCenter: CGPoint(x: maxX - r, y: maxY - r), radius: r, startAngle: .pi / 2, endAngle: 0, clockwise: false)
            path.addLine(to: CGPoint(x: maxX, y: bounds.minY))
        }
        return path
    }
}

// MARK: - "AI Enhanced" chip

class ResumeAIChipView: UIView {

    private let iconImg = UIImageView()
    private let titleLbl = UILabel()

    var title: String = "AI Enhanced" {
        didSet { titleLbl.text = title }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = ResumeColor.tint
        layer.cornerRadius = 11

        iconImg.image = UIImage(systemName: "sparkles", withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold))
        iconImg.tintColor = ResumeColor.accent
        iconImg.contentMode = .scaleAspectFit

        titleLbl.text = title
        titleLbl.textColor = ResumeColor.accent
        titleLbl.setFont(style: .medium, size: 11.5)

        let stack = UIStackView(arrangedSubviews: [iconImg, titleLbl])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 22),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconImg.widthAnchor.constraint(equalToConstant: 11),
            iconImg.heightAnchor.constraint(equalToConstant: 11)
        ])
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
    }
}

// MARK: - Shared field styling

extension UIView {
    /// Border + corner used by text fields / text views on the Customize Your Resume screen.
    func applyResumeFieldStyle() {
        layer.borderWidth = 1
        layer.borderColor = ResumeColor.fieldLine.cgColor
        layer.cornerRadius = 10
        backgroundColor = .white
    }
}

extension UITextField {
    /// Adds left padding (and an optional leading icon) to the text field.
    func setResumeLeftPadding(icon: String? = nil) {
        let width: CGFloat = icon == nil ? 12 : 32
        let container = UIView(frame: CGRect(x: 0, y: 0, width: width, height: 20))
        if let icon = icon {
            let img = UIImageView(frame: CGRect(x: 10, y: 2.5, width: 15, height: 15))
            img.image = UIImage(systemName: icon)
            img.tintColor = ResumeColor.muted
            img.contentMode = .scaleAspectFit
            container.addSubview(img)
        }
        leftView = container
        leftViewMode = .always
    }
}

extension UIImage {
    /// Checkbox image matching the Build My Resume screen.
    static func resumeCheckbox(_ isOn: Bool) -> UIImage? {
        UIImage(systemName: isOn ? "checkmark.square" : "square")
    }
}
