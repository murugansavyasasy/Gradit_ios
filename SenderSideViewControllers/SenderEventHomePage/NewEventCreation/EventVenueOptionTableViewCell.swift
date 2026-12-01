//
//  EventVenueOptionTableViewCell.swift
//  Vs_GradItCollege
//
//  Row shown in the venue dropdown of the New Event screen.
//

import UIKit

class EventVenueOptionTableViewCell: UITableViewCell {

    static let identifier = "EventVenueOptionTableViewCell"

    @IBOutlet weak var statusDotView: UIView!
    @IBOutlet weak var venueNameLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        statusDotView.layer.cornerRadius = 4
        statusDotView.backgroundColor = EventFormPalette.emerald500
        applyHighlight(false)
    }

    func configure(with option: EventVenueOption) {
        venueNameLabel.text = option.displayName
    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        applyHighlight(highlighted)
    }

    private func applyHighlight(_ highlighted: Bool) {
        contentView.backgroundColor = highlighted ? EventFormPalette.purple50 : .white
        venueNameLabel.textColor = highlighted ? EventFormPalette.purple900 : EventFormPalette.slate700
    }
}
