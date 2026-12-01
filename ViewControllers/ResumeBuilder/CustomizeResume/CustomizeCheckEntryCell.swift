//
//  CustomizeCheckEntryCell.swift
//  Vs_GradItCollege
//

import UIKit

/// A selectable entry (checkbox + title + subtitle), used for the Education section.
/// Selection is toggled from the view controller's didSelectRowAt.
class CustomizeCheckEntryCell: UITableViewCell {

    @IBOutlet weak var CardView: ResumeCardView!
    @IBOutlet weak var DividerView: UIView!
    @IBOutlet weak var CheckImg: UIImageView!
    @IBOutlet weak var TitleLbl: UILabel!
    @IBOutlet weak var SubTitleLbl: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear

        DividerView.backgroundColor = ResumeColor.lineSoft
        CheckImg.tintColor = ResumeColor.accent
        TitleLbl.setFont(style: .medium, size: 15)
        SubTitleLbl.setFont(style: .regular, size: 13)
        SubTitleLbl.textColor = ResumeColor.muted
    }

    func configure(title: String?, subtitle: String?, isSelected: Bool, isFirst: Bool, isLast: Bool) {
        TitleLbl.text = title
        SubTitleLbl.text = subtitle
        SubTitleLbl.isHidden = (subtitle ?? "").isEmpty
        CheckImg.image = .resumeCheckbox(isSelected)
        DividerView.isHidden = isFirst
        CardView.position = isLast ? .bottom : .middle

        accessibilityTraits = isSelected ? [.button, .selected] : .button
        accessibilityLabel = [title, subtitle].compactMap { $0 }.joined(separator: ", ")
    }
}
