//
//  VenueBookedSlotView.swift
//  Vs_GradItCollege
//
//  One booked/requested slot (title, status pill, time, booked by) shown in the venue availability popup.
//

import UIKit

final class VenueBookedSlotView: UIView {

    private let titleLabel = UILabel()
    private let statusLabel = UILabel()
    private let statusPillView = UIView()
    private let timeLabel = UILabel()
    private let bookedByLabel = UILabel()

    init(slot: VenueBookedSlot) {
        super.init(frame: .zero)
        buildLayout()
        configure(with: slot)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildLayout() {
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = EventFormPalette.slate900
        titleLabel.numberOfLines = 0

        statusLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusPillView.layer.cornerRadius = 10
        statusPillView.addSubview(statusLabel)
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: statusPillView.topAnchor, constant: 3),
            statusLabel.bottomAnchor.constraint(equalTo: statusPillView.bottomAnchor, constant: -3),
            statusLabel.leadingAnchor.constraint(equalTo: statusPillView.leadingAnchor, constant: 10),
            statusLabel.trailingAnchor.constraint(equalTo: statusPillView.trailingAnchor, constant: -10)
        ])
        // The title takes the spare width and wraps; the pill stays as wide as its text.
        statusLabel.setContentHuggingPriority(.required, for: .horizontal)
        statusLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        timeLabel.font = UIFont.systemFont(ofSize: 14)
        timeLabel.textColor = EventFormPalette.slate600

        bookedByLabel.font = UIFont.systemFont(ofSize: 13)
        bookedByLabel.textColor = EventFormPalette.slate500
        bookedByLabel.numberOfLines = 0

        let titleRow = UIStackView(arrangedSubviews: [titleLabel, statusPillView])
        titleRow.alignment = .top
        titleRow.spacing = 8

        let stack = UIStackView(arrangedSubviews: [titleRow, timeLabel, bookedByLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.setCustomSpacing(6, after: titleRow)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    private func configure(with slot: VenueBookedSlot) {
        titleLabel.text = slot.title ?? "Event"

        if let display = slot.displaytime, !display.isEmpty {
            timeLabel.text = display
        } else {
            timeLabel.text = [slot.starttime, slot.endtime].compactMap { $0 }.joined(separator: " - ")
        }

        if let bookedBy = slot.bookedby, !bookedBy.isEmpty {
            bookedByLabel.text = "Booked by \(bookedBy)"
        } else {
            bookedByLabel.isHidden = true
        }

        let status = slot.status ?? ""
        statusLabel.text = status
        statusPillView.isHidden = status.isEmpty
        switch status.lowercased() {
        case "booked":
            statusPillView.backgroundColor = EventFormPalette.rose100
            statusLabel.textColor = EventFormPalette.rose700
        case "requested":
            statusPillView.backgroundColor = EventFormPalette.amber100
            statusLabel.textColor = EventFormPalette.amber700
        default:
            statusPillView.backgroundColor = EventFormPalette.slate100
            statusLabel.textColor = EventFormPalette.slate600
        }
    }
}
