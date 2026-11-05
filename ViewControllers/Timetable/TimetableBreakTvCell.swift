//
//  TimetableBreakTvCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Orange dashed break card (`hour_type == "2"`).
class TimetableBreakTvCell: UITableViewCell {

    @IBOutlet weak var cardView: RectangularDashedView!
    @IBOutlet weak var breakIconImg: UIImageView!
    @IBOutlet weak var breakNameLbl: UILabel!
    @IBOutlet weak var breakTimeLbl: UILabel!
    @IBOutlet weak var durationBadgeView: UIView!
    @IBOutlet weak var durationLbl: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear

        cardView.backgroundColor = TimetableColor.breakBackground
        cardView.cornerRadius = 18
        cardView.dashWidth = 3 // half of the stroke is clipped by the rounded bounds
        cardView.dashColor = TimetableColor.breakBorder
        cardView.dashLength = 5
        cardView.betweenDashesSpace = 4

        durationBadgeView.layer.cornerRadius = 13
        durationBadgeView.layer.borderWidth = 1
        durationBadgeView.layer.borderColor = TimetableColor.breakBorder.cgColor

        breakIconImg.image = UIImage(systemName: "cup.and.heat.waves",
                                     withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .medium))

        breakNameLbl.setFont(style: .semibold, size: 18)
        breakTimeLbl.setFont(style: .regular, size: 15)
        durationLbl.setFont(style: .bold, size: 14)
    }

    func configure(with slot: StudentTimetable) {
        breakNameLbl.text = slot.name?.timetableNonEmpty ?? "Break"
        breakTimeLbl.text = slot.timeRangeText

        let duration = TimetableFormatter.displayDuration(slot.duration)
        durationLbl.text = duration
        durationBadgeView.isHidden = duration.isEmpty
    }
}
