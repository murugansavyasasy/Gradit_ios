//
//  PlacementMenuCollectionViewCell.swift
//  Vs_GradItCollege
//
//  One option card on the Placement menu: coloured icon, name, description and arrow.
//  Layout lives in PlacementMenuCollectionViewCell.xib; colours and icons are applied here.
//

import UIKit

final class PlacementMenuCollectionViewCell: UICollectionViewCell {

    static let identifier = "PlacementMenuCollectionViewCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconCircleView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var arrowImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.layer.cornerRadius = 18
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.05
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 6

        iconCircleView.layer.cornerRadius = 30
        nameLabel.textColor = PlacementFeedbackPalette.textPrimary
        descriptionLabel.textColor = PlacementFeedbackPalette.textBody
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.15) {
                self.cardView.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            }
        }
    }

    func configure(with item: PlacementMenuItem) {
        let style = PlacementMenuStyle.style(for: item.id)

        nameLabel.text = item.name
        descriptionLabel.text = item.description

        iconCircleView.backgroundColor = style.background
        iconImageView.image = UIImage(systemName: style.iconName,
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 20, weight: .medium))
        iconImageView.tintColor = style.tint

        arrowImageView.image = UIImage(systemName: "arrow.right",
                                       withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold))
        arrowImageView.tintColor = style.tint

        accessibilityLabel = [item.name, item.description].compactMap { $0 }.joined(separator: ", ")
        isAccessibilityElement = true
        accessibilityTraits = .button
    }
}
