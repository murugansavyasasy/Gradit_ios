//
//  CustomizeChipCvCell.swift
//  Vs_GradItCollege
//

import UIKit

/// A selectable chip in the "Skills & Interests" section.
class CustomizeChipCvCell: UICollectionViewCell {

    @IBOutlet weak var ChipView: UIView!
    @IBOutlet weak var CheckImg: UIImageView!
    @IBOutlet weak var TitleLbl: UILabel!

    static let height: CGFloat = 34
    static let font = UIFont(name: "Poppins-Medium", size: 13) ?? .systemFont(ofSize: 13, weight: .medium)

    override func awakeFromNib() {
        super.awakeFromNib()
        ChipView.layer.cornerRadius = Self.height / 2
        ChipView.layer.borderWidth = 1
        TitleLbl.font = Self.font
        CheckImg.image = UIImage(systemName: "checkmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .bold))
    }

    func configure(title: String, isSelected: Bool) {
        TitleLbl.text = title
        CheckImg.isHidden = !isSelected
        ChipView.layer.borderColor = (isSelected ? ResumeColor.accent : ResumeColor.fieldLine).cgColor
        ChipView.backgroundColor = isSelected ? ResumeColor.tint : .white
        TitleLbl.textColor = isSelected ? ResumeColor.accent : ResumeColor.text2
        CheckImg.tintColor = ResumeColor.accent

        accessibilityLabel = title
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }

    /// Width of the chip for the given title (12 padding each side, 12pt tick + 5 spacing when selected).
    static func width(for title: String, isSelected: Bool, maxWidth: CGFloat) -> CGFloat {
        let textWidth = ceil((title as NSString).size(withAttributes: [.font: font]).width)
        let width = textWidth + 24 + (isSelected ? 17 : 0)
        return min(width, maxWidth)
    }
}
