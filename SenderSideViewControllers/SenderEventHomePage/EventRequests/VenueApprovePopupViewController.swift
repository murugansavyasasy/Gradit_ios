//
//  VenueApprovePopupViewController.swift
//  Vs_GradItCollege
//
//  Bottom sheet for approving a venue request: "Approve this request?" → "Request approved".
//  The ApproveVenueRequest call is made by RequestListViewController through `onConfirm`.
//

import UIKit

@available(iOS 16.0, *)
final class VenueApprovePopupViewController: UIViewController {

    @IBOutlet weak var dimView: UIView!
    @IBOutlet weak var sheetView: UIView!
    @IBOutlet weak var grabberView: UIView!

    // Confirm state
    @IBOutlet weak var confirmStackView: UIStackView!
    @IBOutlet weak var iconBoxView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var summaryCardView: UIView!
    @IBOutlet weak var summaryStripView: UIView!
    @IBOutlet weak var summaryTitleLabel: UILabel!
    @IBOutlet weak var summaryRowsStackView: UIStackView!
    @IBOutlet weak var infoBoxView: UIView!
    @IBOutlet weak var infoIconImageView: UIImageView!
    @IBOutlet weak var infoLabel: UILabel!
    @IBOutlet weak var goBackButton: UIButton!
    @IBOutlet weak var approveButton: UIButton!

    // Success state
    @IBOutlet weak var successStackView: UIStackView!
    @IBOutlet weak var successOuterCircleView: UIView!
    @IBOutlet weak var successInnerCircleView: UIView!
    @IBOutlet weak var successIconImageView: UIImageView!
    @IBOutlet weak var successTitleLabel: UILabel!
    @IBOutlet weak var successMessageLabel: UILabel!
    @IBOutlet weak var doneButton: UIButton!

    /// Called when the user taps "Yes, approve". The caller makes the API call and then calls
    /// `showApproved(result:)` or `showFailure(_:)`.
    var onConfirm: (() -> Void)?

    private var request: VenueRequest!
    private var isLoading = false
    private var isApproved = false

    static func make(request: VenueRequest) -> VenueApprovePopupViewController {
        let vc = VenueApprovePopupViewController(nibName: nil, bundle: nil)
        vc.request = request
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        return vc
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light

        sheetView.layer.cornerRadius = 24
        sheetView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        grabberView.layer.cornerRadius = 2.5
        grabberView.backgroundColor = RequestListPalette.slate300

        configureConfirmState()
        configureSuccessState()
        successStackView.isHidden = true

        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dimTapped)))
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        view.layoutIfNeeded()
        sheetView.transform = CGAffineTransform(translationX: 0, y: sheetView.bounds.height)
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.9, initialSpringVelocity: 0.4) {
            self.sheetView.transform = .identity
        }
    }

    // MARK: - Setup

    private func configureConfirmState() {
        iconBoxView.layer.cornerRadius = 14
        iconBoxView.backgroundColor = RequestListPalette.green50
        iconImageView.image = UIImage(systemName: "checkmark.circle",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold))
        iconImageView.tintColor = RequestListPalette.green600

        titleLabel.text = "Approve this request?"
        subtitleLabel.text = "Please check the details before you approve."
        confirmStackView.setCustomSpacing(16, after: iconBoxView.superview ?? iconBoxView)
        confirmStackView.setCustomSpacing(16, after: subtitleLabel)
        confirmStackView.setCustomSpacing(14, after: summaryCardView)
        confirmStackView.setCustomSpacing(20, after: infoBoxView)

        // Summary card
        summaryCardView.layer.cornerRadius = 12
        summaryCardView.layer.borderWidth = 1
        summaryCardView.layer.borderColor = RequestListPalette.slate200.cgColor
        summaryCardView.backgroundColor = RequestListPalette.slate50
        summaryStripView.backgroundColor = request.venueDisplayColor
        summaryTitleLabel.text = request.title.nonEmpty ?? "Untitled event"

        addSummaryRow(symbol: "calendar", text: plain(request.displaydate.nonEmpty ?? request.eventdate.nonEmpty))
        addSummaryRow(symbol: "clock", text: plain(request.displaytime.nonEmpty))
        addSummaryRow(image: .venueLocationIcon,
                      text: emphasised(request.venuename.nonEmpty, detail: request.location.nonEmpty.map { ", \($0)" }))
        addSummaryRow(symbol: "person",
                      text: emphasised(request.requestedby.nonEmpty, detail: request.department.nonEmpty.map { " \($0)" }))

        // Info box
        infoBoxView.layer.cornerRadius = 12
        infoBoxView.backgroundColor = RequestListPalette.green50
        infoIconImageView.image = UIImage(systemName: "info.circle",
                                          withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
        infoIconImageView.tintColor = RequestListPalette.green700
        infoLabel.textColor = RequestListPalette.green700
        infoLabel.text = "The venue will be booked and the event will be published once you approve."

        var goBack = UIButton.Configuration.plain()
        goBack.background.backgroundColor = RequestListPalette.slate100
        goBack.background.strokeColor = RequestListPalette.slate200
        goBack.background.strokeWidth = 1
        goBack.background.cornerRadius = 14
        goBack.cornerStyle = .fixed
        goBack.baseForegroundColor = RequestListPalette.slate700
        goBack.attributedTitle = buttonTitle("Go back", weight: .semibold)
        apply(goBack, to: goBackButton)

        var approve = UIButton.Configuration.plain()
        approve.background.backgroundColor = RequestListPalette.green800
        approve.background.cornerRadius = 14
        approve.cornerStyle = .fixed
        approve.baseForegroundColor = .white
        approve.attributedTitle = buttonTitle("Yes, approve", weight: .bold)
        apply(approve, to: approveButton)
    }

    private func configureSuccessState() {
        successOuterCircleView.layer.cornerRadius = 48
        successOuterCircleView.backgroundColor = RequestListPalette.green100
        successInnerCircleView.layer.cornerRadius = 30
        successInnerCircleView.backgroundColor = RequestListPalette.green600
        successIconImageView.image = UIImage(systemName: "checkmark",
                                             withConfiguration: UIImage.SymbolConfiguration(pointSize: 26, weight: .bold))
        successIconImageView.tintColor = .white
        successTitleLabel.text = "Request approved"
        successMessageLabel.textColor = RequestListPalette.slate600
        successStackView.setCustomSpacing(16, after: successOuterCircleView.superview ?? successOuterCircleView)
        successStackView.setCustomSpacing(20, after: successMessageLabel)

        var done = UIButton.Configuration.plain()
        done.background.backgroundColor = .priorityColor
        done.background.cornerRadius = 14
        done.cornerStyle = .fixed
        done.baseForegroundColor = .white
        done.attributedTitle = buttonTitle("Done", weight: .bold)
        apply(done, to: doneButton)
    }

    private func addSummaryRow(symbol: String, text: NSAttributedString?) {
        addSummaryRow(image: UIImage(systemName: symbol,
                                     withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .regular)),
                      text: text)
    }

    private func addSummaryRow(image: UIImage?, text: NSAttributedString?) {
        guard let text = text else { return }
        let icon = UIImageView(image: image)
        icon.tintColor = RequestListPalette.slate500
        icon.contentMode = .scaleAspectFit
        icon.widthAnchor.constraint(equalToConstant: 16).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 16).isActive = true
        icon.setContentHuggingPriority(.required, for: .horizontal)

        let label = UILabel()
        label.attributedText = text
        label.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [icon, label])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 8
        summaryRowsStackView.addArrangedSubview(row)
    }

    private func plain(_ text: String?) -> NSAttributedString? {
        text.map {
            NSAttributedString(string: $0, attributes: [
                .font: UIFont.systemFont(ofSize: 14, weight: .medium),
                .foregroundColor: RequestListPalette.slate700
            ])
        }
    }

    /// Bold primary value followed by a lighter detail, e.g. "abdul kalam block, 3rd floor".
    private func emphasised(_ primary: String?, detail: String?) -> NSAttributedString? {
        guard let primary = primary else { return nil }
        let text = NSMutableAttributedString(string: primary, attributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: RequestListPalette.slate900
        ])
        if let detail = detail {
            text.append(NSAttributedString(string: detail, attributes: [
                .font: UIFont.systemFont(ofSize: 13),
                .foregroundColor: RequestListPalette.slate500
            ]))
        }
        return text
    }

    private func apply(_ config: UIButton.Configuration, to button: UIButton) {
        button.setTitle(nil, for: .normal)
        button.configuration = config
    }

    private func buttonTitle(_ text: String, weight: UIFont.Weight) -> AttributedString {
        var title = AttributedString(text)
        title.font = UIFont.systemFont(ofSize: 16, weight: weight)
        return title
    }

    // MARK: - States (called by RequestListViewController)

    func setLoading(_ loading: Bool) {
        isLoading = loading
        approveButton.isEnabled = !loading
        goBackButton.isEnabled = !loading
    }

    /// Switches the sheet to "Request approved".
    func showApproved(result: VenueRequestActionData?) {
        isApproved = true

        let title = request.title.nonEmpty ?? "The event"
        var when = request.displaydate.nonEmpty ?? request.eventdate.nonEmpty ?? ""
        if let time = request.displaytime.nonEmpty {
            when += when.isEmpty ? time : ", \(time)"
        }
        let venue = request.venuename.nonEmpty ?? "the venue"
        var message = "\u{201C}\(title)\u{201D} is booked at \(venue)"
        if !when.isEmpty { message += " on \(when)" }
        message += result?.eventpublished == false ? "." : ", and the event is now published."
        if let autoRejected = result?.autorejected, autoRejected > 0 {
            message += autoRejected == 1
                ? "\n\n1 overlapping request was rejected."
                : "\n\n\(autoRejected) overlapping requests were rejected."
        }
        successMessageLabel.text = message

        UIView.transition(with: sheetView, duration: 0.25, options: .transitionCrossDissolve) {
            self.confirmStackView.isHidden = true
            self.successStackView.isHidden = false
        }
    }

    func showFailure(_ message: String) {
        showAlert(message)
    }

    // MARK: - Actions

    @IBAction func goBackTapped(_ sender: Any) {
        close()
    }

    @IBAction func approveTapped(_ sender: Any) {
        guard !isLoading else { return }
        onConfirm?()
    }

    @IBAction func doneTapped(_ sender: Any) {
        close()
    }

    @objc private func dimTapped() {
        guard !isLoading else { return }
        close()
    }

    private func close() {
        UIView.animate(withDuration: 0.2, animations: {
            self.sheetView.transform = CGAffineTransform(translationX: 0, y: self.sheetView.bounds.height)
        }, completion: { _ in
            self.dismiss(animated: true)
        })
    }
}
