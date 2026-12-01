//
//  RequestModeSwitcherView.swift
//  Vs_GradItCollege
//
//  "My Requests | Approve Venue" switcher shown on the Request List when the user has both accesses.
//  Placed in RequestListViewController.xib; the two segments are built here.
//

import UIKit

final class RequestModeSwitcherView: UIView {

    var onSelect: ((RequestListMode) -> Void)?

    private let stackView = UIStackView()
    private var segments: [RequestListMode: RequestModeSegment] = [:]

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = RequestListPalette.slate100
        layer.cornerRadius = 14

        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4)
        ])

        for mode in RequestListMode.allCases {
            let segment = RequestModeSegment(mode: mode)
            segment.addTarget(self, action: #selector(segmentTapped(_:)), for: .touchUpInside)
            stackView.addArrangedSubview(segment)
            segments[mode] = segment
        }
    }

    func configure(selected: RequestListMode, counts: [RequestListMode: Int]) {
        for (mode, segment) in segments {
            segment.update(count: counts[mode] ?? 0, isSelected: mode == selected)
        }
    }

    @objc private func segmentTapped(_ sender: RequestModeSegment) {
        onSelect?(sender.mode)
    }
}

/// One tab of the switcher: icon, title and count badge.
private final class RequestModeSegment: UIControl {

    let mode: RequestListMode

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let badgeView = UIView()
    private let badgeLabel = UILabel()

    init(mode: RequestListMode) {
        self.mode = mode
        super.init(frame: .zero)

        layer.cornerRadius = 11
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowRadius = 3

        iconView.image = UIImage(systemName: mode.tabSymbolName,
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
        iconView.contentMode = .scaleAspectFit
        iconView.setContentHuggingPriority(.required, for: .horizontal)

        titleLabel.text = mode.tabTitle
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.8

        badgeLabel.font = .systemFont(ofSize: 12, weight: .bold)
        badgeLabel.textAlignment = .center
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgeView.layer.cornerRadius = 11
        badgeView.addSubview(badgeLabel)
        badgeView.setContentHuggingPriority(.required, for: .horizontal)
        badgeView.setContentCompressionResistancePriority(.required, for: .horizontal)
        NSLayoutConstraint.activate([
            badgeView.heightAnchor.constraint(equalToConstant: 22),
            badgeView.widthAnchor.constraint(greaterThanOrEqualToConstant: 22),
            badgeLabel.centerYAnchor.constraint(equalTo: badgeView.centerYAnchor),
            badgeLabel.leadingAnchor.constraint(equalTo: badgeView.leadingAnchor, constant: 6),
            badgeLabel.trailingAnchor.constraint(equalTo: badgeView.trailingAnchor, constant: -6)
        ])

        let content = UIStackView(arrangedSubviews: [iconView, titleLabel, badgeView])
        content.axis = .horizontal
        content.alignment = .center
        content.spacing = 8
        content.isUserInteractionEnabled = false
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)
        NSLayoutConstraint.activate([
            content.centerXAnchor.constraint(equalTo: centerXAnchor),
            content.centerYAnchor.constraint(equalTo: centerYAnchor),
            content.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 8),
            content.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -8)
        ])

        isAccessibilityElement = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func update(count: Int, isSelected selected: Bool) {
        badgeLabel.text = "\(count)"
        badgeLabel.textColor = mode.countTextColor
        badgeView.backgroundColor = mode.countBackgroundColor

        let tint: UIColor = selected ? .priorityColor : RequestListPalette.slate500
        iconView.tintColor = tint
        titleLabel.textColor = tint
        backgroundColor = selected ? .white : .clear
        layer.shadowOpacity = selected ? 0.08 : 0

        accessibilityLabel = "\(mode.tabTitle), \(count)"
        accessibilityTraits = selected ? [.button, .selected] : .button
    }
}
