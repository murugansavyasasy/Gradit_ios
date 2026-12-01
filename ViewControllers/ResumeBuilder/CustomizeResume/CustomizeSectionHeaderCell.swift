//
//  CustomizeSectionHeaderCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Header row of a section card on the Customize Your Resume screen.
/// Tapping the row expands / collapses the section, the pill toggles Included / Hidden.
class CustomizeSectionHeaderCell: UITableViewCell {

    @IBOutlet weak var CardView: ResumeCardView!
    @IBOutlet weak var IconView: UIView!
    @IBOutlet weak var IconImg: UIImageView!
    @IBOutlet weak var TitleLbl: UILabel!
    @IBOutlet weak var SubTitleLbl: UILabel!
    @IBOutlet weak var AIChip: ResumeAIChipView!
    @IBOutlet weak var IncludeBtn: UIButton!
    @IBOutlet weak var ChevronImg: UIImageView!
    @IBOutlet weak var DividerView: UIView!

    var onIncludeTapped: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear

        IconView.backgroundColor = ResumeColor.tint
        IconView.layer.cornerRadius = 12
        IconImg.tintColor = ResumeColor.accent

        TitleLbl.setFont(style: .semibold, size: 15)
        SubTitleLbl.setFont(style: .regular, size: 12.5)
        SubTitleLbl.textColor = ResumeColor.muted

        ChevronImg.tintColor = ResumeColor.text2
        DividerView.backgroundColor = ResumeColor.lineSoft
    }

    func configure(title: String, icon: String, subtitle: String?, isAI: Bool, isIncluded: Bool, isExpanded: Bool) {
        TitleLbl.text = title
        TitleLbl.textColor = isIncluded ? .black : ResumeColor.hiddenTitle
        IconImg.image = UIImage(systemName: icon)

        AIChip.isHidden = !isAI
        SubTitleLbl.isHidden = isAI
        SubTitleLbl.text = subtitle

        ChevronImg.image = UIImage(systemName: isExpanded ? "chevron.up" : "chevron.down",
                                   withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold))

        CardView.position = isExpanded ? .top : .single
        DividerView.isHidden = !isExpanded

        configureIncludeButton(isIncluded: isIncluded, title: title)
    }

    private func configureIncludeButton(isIncluded: Bool, title: String) {
        var config = UIButton.Configuration.filled()
        config.cornerStyle = .capsule
        config.baseBackgroundColor = isIncluded ? ResumeColor.okBg : ResumeColor.offBg
        config.baseForegroundColor = isIncluded ? ResumeColor.ok : ResumeColor.muted
        config.image = UIImage(systemName: isIncluded ? "eye" : "eye.slash",
                               withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold))
        config.imagePadding = 4
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 9, bottom: 0, trailing: 9)
        var attr = AttributedString(isIncluded ? "Included" : "Hidden")
        attr.font = UIFont(name: "Poppins-Medium", size: 12) ?? .systemFont(ofSize: 12, weight: .medium)
        config.attributedTitle = attr
        IncludeBtn.configuration = config
        IncludeBtn.accessibilityLabel = "Include \(title) in resume"
        IncludeBtn.accessibilityValue = isIncluded ? "Included" : "Hidden"
    }

    @IBAction func IncludeAct(_ sender: Any) {
        onIncludeTapped?()
    }
}
