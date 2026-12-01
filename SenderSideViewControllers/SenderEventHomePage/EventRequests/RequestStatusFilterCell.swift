//
//  RequestStatusFilterCell.swift
//  Vs_GradItCollege
//
//  Horizontal status filter chip ("Waiting  1") on the Request List screen.
//

import UIKit

class RequestStatusFilterCell: UICollectionViewCell {

    static let identifier = "RequestStatusFilterCell"

    @IBOutlet weak var chipView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var countBadgeView: UIView!
    @IBOutlet weak var countLabel: UILabel!

    private static let titleFont = UIFont.systemFont(ofSize: 15, weight: .semibold)
    private static let countFont = UIFont.systemFont(ofSize: 12, weight: .bold)
    private static let horizontalPadding: CGFloat = 14
    private static let badgeSpacing: CGFloat = 8
    private static let badgeHeight: CGFloat = 22

    override func awakeFromNib() {
        super.awakeFromNib()
        titleLabel.font = Self.titleFont
        countLabel.font = Self.countFont
        chipView.layer.cornerRadius = 19
        chipView.layer.borderWidth = 1
        countBadgeView.layer.cornerRadius = Self.badgeHeight / 2
    }

    func configure(status: RequestStatus, count: Int, isSelected selected: Bool) {
        titleLabel.text = status.filterTitle
        countLabel.text = "\(count)"

        if selected {
            chipView.backgroundColor = .priorityColor
            chipView.layer.borderColor = UIColor.priorityColor.cgColor
            titleLabel.textColor = .white
            countBadgeView.backgroundColor = UIColor.white.withAlphaComponent(0.22)
            countLabel.textColor = .white
        } else {
            chipView.backgroundColor = .white
            chipView.layer.borderColor = RequestListPalette.slate200.cgColor
            titleLabel.textColor = RequestListPalette.slate700
            countBadgeView.backgroundColor = status.countBackgroundColor
            countLabel.textColor = status.countTextColor
        }

        accessibilityLabel = "\(status.filterTitle), \(count)"
        accessibilityTraits = selected ? [.button, .selected] : .button
        isAccessibilityElement = true
    }

    /// Width that fits the title and count badge, used by the flow layout.
    static func size(for status: RequestStatus, count: Int) -> CGSize {
        let titleWidth = (status.filterTitle as NSString).size(withAttributes: [.font: titleFont]).width
        let countWidth = ("\(count)" as NSString).size(withAttributes: [.font: countFont]).width
        let badgeWidth = max(badgeHeight, countWidth + 12)
        let width = horizontalPadding + ceil(titleWidth) + badgeSpacing + ceil(badgeWidth) + horizontalPadding - 4
        return CGSize(width: width, height: 38)
    }
}
