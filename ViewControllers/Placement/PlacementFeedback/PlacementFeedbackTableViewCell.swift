//
//  PlacementFeedbackTableViewCell.swift
//  Vs_GradItCollege
//
//  One feedback card: topic, "Replied" chip, posted date, message and the latest reply (if any).
//  Layout lives in PlacementFeedbackTableViewCell.xib; colours and icons are applied here.
//

import UIKit

final class PlacementFeedbackTableViewCell: UITableViewCell {

    static let identifier = "PlacementFeedbackTableViewCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var topicLabel: UILabel!
    @IBOutlet weak var repliedChipView: UIView!
    @IBOutlet weak var repliedIconImageView: UIImageView!
    @IBOutlet weak var repliedLabel: UILabel!
    @IBOutlet weak var dateRowStackView: UIStackView!
    @IBOutlet weak var calendarImageView: UIImageView!
    @IBOutlet weak var postedOnLabel: UILabel!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var messageLabel: UILabel!

    @IBOutlet weak var replyContainerView: UIView!
    @IBOutlet weak var replyIconImageView: UIImageView!
    @IBOutlet weak var replyFromLabel: UILabel!
    @IBOutlet weak var replyTimeLabel: UILabel!
    @IBOutlet weak var replyMessageLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.layer.cornerRadius = 16
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.05
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 6

        topicLabel.textColor = PlacementFeedbackPalette.textPrimary

        repliedChipView.backgroundColor = PlacementFeedbackPalette.green50
        repliedChipView.layer.cornerRadius = 12
        repliedIconImageView.image = UIImage(systemName: "checkmark",
                                             withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold))
        repliedIconImageView.tintColor = PlacementFeedbackPalette.green700
        repliedLabel.textColor = PlacementFeedbackPalette.green700

        calendarImageView.image = UIImage(systemName: "calendar",
                                          withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .regular))
        calendarImageView.tintColor = PlacementFeedbackPalette.textMuted
        postedOnLabel.textColor = PlacementFeedbackPalette.textMuted

        dividerView.backgroundColor = PlacementFeedbackPalette.divider
        messageLabel.textColor = PlacementFeedbackPalette.textBody

        replyContainerView.backgroundColor = PlacementFeedbackPalette.indigo50
        replyContainerView.layer.cornerRadius = 10
        replyIconImageView.image = UIImage(systemName: "arrowshape.turn.up.left",
                                           withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .regular))
        replyIconImageView.tintColor = PlacementFeedbackPalette.indigo
        replyFromLabel.textColor = PlacementFeedbackPalette.indigo
        replyTimeLabel.textColor = PlacementFeedbackPalette.textMuted
        replyMessageLabel.textColor = PlacementFeedbackPalette.textPrimary

        mainStackView.setCustomSpacing(12, after: dateRowStackView)
        mainStackView.setCustomSpacing(12, after: dividerView)
        mainStackView.setCustomSpacing(14, after: messageLabel)
    }

    // MARK: - Configure

    func configure(with feedback: PlacementFeedback) {
        topicLabel.text = feedback.topic
        messageLabel.text = feedback.message
        postedOnLabel.text = "Posted on  \(PlacementFeedbackDate.displayDate(feedback.createdOn))"

        let reply = feedback.lastReply
        let hasReply = reply?.message.nonEmpty != nil
        repliedChipView.isHidden = !(feedback.status?.lowercased() == "replied" || hasReply)

        replyContainerView.isHidden = !hasReply
        replyFromLabel.text = reply?.from
        replyTimeLabel.text = PlacementFeedbackDate.displayDateTime(reply?.createdOn)
        replyMessageLabel.text = reply?.message
    }
}
