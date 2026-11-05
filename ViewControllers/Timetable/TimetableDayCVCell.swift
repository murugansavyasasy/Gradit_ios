//
//  TimetableDayCVCell.swift
//  Vs_GradItCollege
//

import UIKit

class TimetableDayCVCell: UICollectionViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var dayLbl: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        containerView.layer.cornerRadius = 12
        containerView.layer.borderWidth = 1
        dayLbl.setFont(style: .semibold, size: 15)
    }

    func configure(day: TimetableDay, isSelected: Bool) {
        dayLbl.text = day.shortName
        containerView.backgroundColor = isSelected ? TimetableColor.primary : .white
        containerView.layer.borderColor = (isSelected ? TimetableColor.primary : TimetableColor.border).cgColor
        dayLbl.textColor = isSelected ? .white : TimetableColor.textDark
        accessibilityLabel = day.fullName
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }
}
