//
//  RequestListTableViewCell.swift
//  Vs_GradItCollege
//
//  Venue booking request card on the Request List screen.
//  Only displays data; all actions are forwarded through closures to the view controller.
//

import UIKit

class RequestListTableViewCell: UITableViewCell {

    static let identifier = "RequestListTableViewCell"

    // MARK: - Outlets
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var statusStripView: UIView!

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var moreButton: UIButton!

    @IBOutlet weak var badgeView: UIView!
    @IBOutlet weak var badgeIconImageView: UIImageView!
    @IBOutlet weak var badgeLabel: UILabel!

    @IBOutlet weak var dateIconImageView: UIImageView!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var timeIconImageView: UIImageView!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var pinIconImageView: UIImageView!
    @IBOutlet weak var venueColorView: UIView!
    @IBOutlet weak var venueLabel: UILabel!

    @IBOutlet weak var descriptionStackView: UIStackView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var readMoreButton: UIButton!

    @IBOutlet weak var statusInfoView: UIView!
    @IBOutlet weak var statusInfoIconImageView: UIImageView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var decisionLabel: UILabel!
    @IBOutlet weak var reasonStackView: UIStackView!
    @IBOutlet weak var reasonSeparatorView: UIView!
    @IBOutlet weak var reasonTitleLabel: UILabel!
    @IBOutlet weak var reasonBoxView: UIView!
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var conflictLabel: UILabel!

    // Approve Venue only
    @IBOutlet weak var requesterView: UIView!
    @IBOutlet weak var requesterAvatarView: UIView!
    @IBOutlet weak var requesterInitialsLabel: UILabel!
    @IBOutlet weak var requesterNameLabel: UILabel!
    @IBOutlet weak var requesterDepartmentLabel: UILabel!
    @IBOutlet weak var reviewActionsStackView: UIStackView!
    @IBOutlet weak var rejectButton: UIButton!
    @IBOutlet weak var approveButton: UIButton!

    @IBOutlet weak var requestedOnLabel: UILabel!
    @IBOutlet weak var bookingIdLabel: UILabel!

    // MARK: - Callbacks
    var onToggleDescription: (() -> Void)?
    var onEditRequest: (() -> Void)?
    var onCancelRequest: (() -> Void)?
    var onApproveRequest: (() -> Void)?
    var onRejectRequest: (() -> Void)?

    /// Number of description lines shown while collapsed.
    static let collapsedDescriptionLines = 2
    /// Horizontal space taken by the card margins (16 + 16) and the card's content insets (20 + 16).
    static let descriptionHorizontalInset: CGFloat = 68

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        cardView.layer.cornerRadius = 16
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = RequestListPalette.slate200.cgColor

        badgeView.layer.cornerRadius = 12
        badgeView.layer.borderWidth = 1
        statusInfoView.layer.cornerRadius = 12
        reasonBoxView.layer.cornerRadius = 8
        venueColorView.layer.cornerRadius = 2

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .regular)
        dateIconImageView.image = UIImage(systemName: "calendar", withConfiguration: iconConfig)
        timeIconImageView.image = UIImage(systemName: "clock", withConfiguration: iconConfig)
        pinIconImageView.image = .venueLocationIcon
        [dateIconImageView, timeIconImageView, pinIconImageView].forEach { $0?.tintColor = RequestListPalette.slate500 }

        moreButton.setImage(UIImage(systemName: "ellipsis",
                                    withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .bold))?
                                .withRenderingMode(.alwaysTemplate), for: .normal)
        // Vertical three-dot icon, as in the design.
        moreButton.transform = CGAffineTransform(rotationAngle: .pi / 2)
        moreButton.tintColor = RequestListPalette.slate600
        moreButton.showsMenuAsPrimaryAction = true
        moreButton.accessibilityLabel = "More options"

        readMoreButton.tintColor = .priorityColor
        readMoreButton.setTitleColor(.priorityColor, for: .normal)
        readMoreButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)

        requesterAvatarView.layer.cornerRadius = 16
        requesterAvatarView.backgroundColor = RequestListPalette.teal50
        requesterInitialsLabel.textColor = RequestListPalette.teal700
        conflictLabel.textColor = RequestListPalette.amber600
        setupReviewButtons()
    }

    private func setupReviewButtons() {
        var reject = UIButton.Configuration.plain()
        reject.background.backgroundColor = .white
        reject.background.strokeColor = RequestListPalette.red200
        reject.background.strokeWidth = 1
        reject.background.cornerRadius = 12
        reject.cornerStyle = .fixed
        reject.baseForegroundColor = RequestListPalette.red700
        reject.image = UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        reject.imagePadding = 8
        reject.attributedTitle = reviewButtonTitle("Reject")
        rejectButton.setTitle(nil, for: .normal)
        rejectButton.configuration = reject

        var approve = UIButton.Configuration.plain()
        approve.background.backgroundColor = RequestListPalette.green800
        approve.background.cornerRadius = 12
        approve.cornerStyle = .fixed
        approve.baseForegroundColor = .white
        approve.image = UIImage(systemName: "checkmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        approve.imagePadding = 8
        approve.attributedTitle = reviewButtonTitle("Approve")
        approveButton.setTitle(nil, for: .normal)
        approveButton.configuration = approve
    }

    private func reviewButtonTitle(_ text: String) -> AttributedString {
        var title = AttributedString(text)
        title.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        return title
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onToggleDescription = nil
        onEditRequest = nil
        onCancelRequest = nil
        onApproveRequest = nil
        onRejectRequest = nil
        moreButton.menu = nil
    }

    // MARK: - Configuration

    /// - Parameters:
    ///   - isExpanded: whether the description is shown in full (tracked by the view controller per bookingid).
    ///   - tableWidth: current table width, used to decide whether "Read more" is needed.
    ///   - mode: My Requests shows the Edit/Cancel menu; Approve Venue shows the requester and Approve/Reject.
    func configure(with request: VenueRequest, isExpanded: Bool, tableWidth: CGFloat, mode: RequestListMode = .myRequests) {
        let status = request.requestStatus

        configureHeader(request, status: status, mode: mode)
        configureDetails(request)
        configureDescription(request, isExpanded: isExpanded, tableWidth: tableWidth)
        configureStatusInfo(request, status: status, mode: mode)
        configureReview(request, status: status, mode: mode)

        requestedOnLabel.text = request.requestedon.nonEmpty.map { "Requested on \($0)" }
        requestedOnLabel.isHidden = requestedOnLabel.text == nil
        bookingIdLabel.text = request.bookingid.map { "#\($0)" }
        bookingIdLabel.isHidden = true//bookingIdLabel.text == nil

        // Strip follows the venue colour (as in the design); cancelled and expired requests are greyed out.
        let isInactive = status == .cancelled || status == .expired
        statusStripView.backgroundColor = isInactive ? RequestListPalette.slate300 : request.venueDisplayColor
    }

    private func configureHeader(_ request: VenueRequest, status: RequestStatus?, mode: RequestListMode) {
        let title = request.title.nonEmpty ?? "Untitled event"
        if status == .expired {
            titleLabel.attributedText = NSAttributedString(string: title, attributes: [
                .foregroundColor: RequestListPalette.slate500,
                .font: UIFont.boldSystemFont(ofSize: 17)
            ])
        } else if status == .cancelled {
            titleLabel.attributedText = NSAttributedString(string: title, attributes: [
                .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                .foregroundColor: RequestListPalette.slate400,
                .font: UIFont.boldSystemFont(ofSize: 17)
            ])
        } else {
            titleLabel.attributedText = NSAttributedString(string: title, attributes: [
                .foregroundColor: RequestListPalette.slate900,
                .font: UIFont.boldSystemFont(ofSize: 17)
            ])
        }

        // Status badge
        let badgeStyle = status ?? .all
        badgeView.backgroundColor = badgeStyle.lightColor
        badgeView.layer.borderColor = badgeStyle.borderColor.cgColor
        badgeIconImageView.image = UIImage(systemName: badgeStyle.symbolName,
                                           withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        badgeIconImageView.tintColor = badgeStyle.tintColor
        badgeLabel.textColor = badgeStyle.tintColor
        badgeLabel.text = request.statuslabel.nonEmpty ?? status?.defaultBadgeTitle ?? request.status.nonEmpty ?? "-"

        // Edit/Cancel: only the requester, and only while the request is waiting for approval.
        if mode == .myRequests && status == .pending {
            moreButton.isHidden = false
            moreButton.menu = makeActionsMenu()
        } else {
            moreButton.isHidden = true
            moreButton.menu = nil
        }
    }

    private func makeActionsMenu() -> UIMenu {
        let edit = UIAction(title: "Edit request", image: UIImage(systemName: "pencil")) { [weak self] _ in
            self?.onEditRequest?()
        }
        let cancel = UIAction(title: "Cancel request", image: UIImage(systemName: "xmark.circle"),
                              attributes: .destructive) { [weak self] _ in
            self?.onCancelRequest?()
        }
        return UIMenu(children: [edit, cancel])
    }

    private func configureDetails(_ request: VenueRequest) {
        dateLabel.text = request.displaydate.nonEmpty ?? request.eventdate.nonEmpty ?? "-"

        if let display = request.displaytime.nonEmpty {
            timeLabel.text = display
        } else {
            let range = [request.starttime.nonEmpty, request.endtime.nonEmpty].compactMap { $0 }
            timeLabel.text = range.isEmpty ? "-" : range.joined(separator: " - ")
        }

        venueColorView.backgroundColor = request.venueDisplayColor
        let venue = NSMutableAttributedString(string: request.venuename.nonEmpty ?? "Venue not specified", attributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: RequestListPalette.slate900
        ])
        if let location = request.location.nonEmpty {
            venue.append(NSAttributedString(string: ", \(location)", attributes: [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: RequestListPalette.slate500
            ]))
        }
        venueLabel.attributedText = venue
    }

    private func configureDescription(_ request: VenueRequest, isExpanded: Bool, tableWidth: CGFloat) {
        guard let description = request.description.nonEmpty else {
            descriptionStackView.isHidden = true
            descriptionLabel.text = nil
            readMoreButton.isHidden = true
            return
        }

        descriptionStackView.isHidden = false
        descriptionLabel.text = description

        let textWidth = max(tableWidth - Self.descriptionHorizontalInset, 1)
        let font = descriptionLabel.font ?? .systemFont(ofSize: 14)
        let fullHeight = (description as NSString).boundingRect(
            with: CGSize(width: textWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font],
            context: nil
        ).height
        let needsToggle = ceil(fullHeight) > ceil(font.lineHeight * CGFloat(Self.collapsedDescriptionLines)) + 1

        descriptionLabel.numberOfLines = (needsToggle && !isExpanded) ? Self.collapsedDescriptionLines : 0
        readMoreButton.isHidden = !needsToggle
        UIView.performWithoutAnimation {
            readMoreButton.setTitle(isExpanded ? "Read less" : "Read more", for: .normal)
            readMoreButton.layoutIfNeeded()
        }
    }

    private func configureStatusInfo(_ request: VenueRequest, status: RequestStatus?, mode: RequestListMode) {
        // Reset everything first so reused cells never show stale status details.
        messageLabel.text = nil
        decisionLabel.text = nil
        reasonLabel.text = nil
        reasonTitleLabel.text = nil
        conflictLabel.text = nil
        messageLabel.isHidden = true
        decisionLabel.isHidden = true
        reasonStackView.isHidden = true
        conflictLabel.isHidden = true

        guard let status = status else {
            statusInfoView.isHidden = true
            return
        }

        statusInfoView.backgroundColor = status.lightColor
        statusInfoIconImageView.image = UIImage(systemName: status.symbolName,
                                                withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold))
        statusInfoIconImageView.tintColor = status.tintColor
        messageLabel.textColor = (status == .cancelled || status == .expired) ? RequestListPalette.slate700 : status.tintColor

        if let message = request.eventmessage.nonEmpty {
            messageLabel.text = message
            messageLabel.isHidden = false
        }

        let detail: String?
        if status == .pending && mode == .approvals {
            detail = request.reviewWaitingText
        } else if status == .pending {
            detail = request.approver.nonEmpty.map { "Approver: \($0)" }
        } else {
            detail = request.decisionText
        }
        if let detail = detail {
            decisionLabel.text = detail
            decisionLabel.isHidden = false
        }

        if let reasonTitle = status.reasonTitle, let remarks = request.remarks.nonEmpty {
            reasonTitleLabel.text = reasonTitle
            reasonLabel.text = remarks
            reasonSeparatorView.backgroundColor = status.borderColor
            reasonStackView.isHidden = false
        }

        if mode == .approvals && status == .pending && request.hasconflict == true {
            conflictLabel.text = "This slot overlaps with another request. Approving will reject the overlapping request(s)."
            conflictLabel.isHidden = false
        }

        statusInfoView.isHidden = messageLabel.isHidden && decisionLabel.isHidden
            && reasonStackView.isHidden && conflictLabel.isHidden
    }

    /// Requester row and Approve/Reject buttons (Approve Venue list only).
    private func configureReview(_ request: VenueRequest, status: RequestStatus?, mode: RequestListMode) {
        guard mode == .approvals else {
            requesterView.isHidden = true
            reviewActionsStackView.isHidden = true
            return
        }

        if let name = request.requestedby.nonEmpty {
            requesterNameLabel.text = name
            requesterInitialsLabel.text = request.requesterInitials
            requesterDepartmentLabel.text = request.department.nonEmpty
            requesterDepartmentLabel.isHidden = request.department.nonEmpty == nil
            requesterView.isHidden = false
        } else {
            requesterView.isHidden = true
        }

        // Already processed requests, or ones this user isn't allowed to act on, get no buttons.
        let isPending = status == .pending
        approveButton.isHidden = !(isPending && request.canapprove == true)
        rejectButton.isHidden = !(isPending && request.canreject == true)
        reviewActionsStackView.isHidden = approveButton.isHidden && rejectButton.isHidden
    }

    // MARK: - Actions

    @IBAction func readMoreTapped(_ sender: UIButton) {
        onToggleDescription?()
    }

    @IBAction func approveTapped(_ sender: UIButton) {
        onApproveRequest?()
    }

    @IBAction func rejectTapped(_ sender: UIButton) {
        onRejectRequest?()
    }
}
