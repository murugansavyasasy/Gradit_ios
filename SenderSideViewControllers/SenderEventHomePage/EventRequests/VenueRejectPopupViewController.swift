//
//  VenueRejectPopupViewController.swift
//  Vs_GradItCollege
//
//  "Reject this request?" popup with a required reason (max 250 characters).
//  The RejectVenueRequest call is made by RequestListViewController through `onSubmit`.
//

import UIKit

@available(iOS 16.0, *)
final class VenueRejectPopupViewController: UIViewController {

    @IBOutlet weak var dimView: UIView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconBoxView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var requestTitleLabel: UILabel!
    @IBOutlet weak var requestDetailLabel: UILabel!
    @IBOutlet weak var reasonTitleLabel: UILabel!
    @IBOutlet weak var reasonCountLabel: UILabel!
    @IBOutlet weak var reasonFieldView: UIView!
    @IBOutlet weak var reasonTextView: UITextView!
    @IBOutlet weak var reasonPlaceholderLabel: UILabel!
    @IBOutlet weak var errorStackView: UIStackView!
    @IBOutlet weak var errorIconImageView: UIImageView!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var helperLabel: UILabel!
    @IBOutlet weak var goBackButton: UIButton!
    @IBOutlet weak var rejectButton: UIButton!

    /// Called with the trimmed reason when the user taps Reject. The caller makes the API call and then
    /// dismisses this popup or calls `showFailure(_:)`.
    var onSubmit: ((String) -> Void)?

    private let reasonMaxLength = 250
    private var request: VenueRequest!
    private var isLoading = false

    static func make(request: VenueRequest) -> VenueRejectPopupViewController {
        let vc = VenueRejectPopupViewController(nibName: nil, bundle: nil)
        vc.request = request
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        return vc
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light

        // Keep the card above the keyboard while typing the reason.
        view.keyboardLayoutGuide.topAnchor
            .constraint(greaterThanOrEqualTo: cardView.bottomAnchor, constant: 16).isActive = true

        configureHeader()
        configureReasonField()
        configureButtons()
        setError(visible: false)

        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dimTapped)))
        cardView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 0.85, initialSpringVelocity: 0.5) {
            self.cardView.transform = .identity
        }
    }

    // MARK: - Setup

    private func configureHeader() {
        cardView.layer.cornerRadius = 20
        iconBoxView.layer.cornerRadius = 12
        iconBoxView.backgroundColor = RequestListPalette.red50
        iconImageView.image = UIImage(systemName: "xmark.circle",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold))
        iconImageView.tintColor = RequestListPalette.red700

        titleLabel.text = "Reject this request?"
        requestTitleLabel.text = request.title.nonEmpty ?? "Untitled event"

        // "Wed, 25 Nov 2026, 12:57 PM - 12:58 PM at Seminar Hall"
        var detail = [request.displaydate.nonEmpty ?? request.eventdate.nonEmpty, request.displaytime.nonEmpty]
            .compactMap { $0 }
            .joined(separator: ", ")
        if let venue = request.venuename.nonEmpty {
            detail += detail.isEmpty ? venue : " at \(venue)"
        }
        requestDetailLabel.text = detail
        requestDetailLabel.isHidden = detail.isEmpty
    }

    private func configureReasonField() {
        let title = NSMutableAttributedString(string: "Reason for rejection", attributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: RequestListPalette.slate700
        ])
        title.append(NSAttributedString(string: " *", attributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: RequestListPalette.red600
        ]))
        reasonTitleLabel.attributedText = title

        reasonFieldView.layer.cornerRadius = 12
        reasonFieldView.layer.borderWidth = 1.5
        reasonTextView.delegate = self
        reasonTextView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        reasonTextView.textContainer.lineFragmentPadding = 4
        reasonPlaceholderLabel.text = "Tell the requester why the event is being rejected"
        reasonPlaceholderLabel.textColor = RequestListPalette.slate400

        errorIconImageView.image = UIImage(systemName: "exclamationmark.circle",
                                           withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        errorIconImageView.tintColor = RequestListPalette.red700
        errorLabel.textColor = RequestListPalette.red700
        errorLabel.text = "Please enter a reason to reject this event."
        helperLabel.textColor = RequestListPalette.slate500
        helperLabel.text = "The requester will see this reason."

        updateCount()
    }

    private func configureButtons() {
        var goBack = UIButton.Configuration.plain()
        goBack.background.backgroundColor = RequestListPalette.slate100
        goBack.background.strokeColor = RequestListPalette.slate200
        goBack.background.strokeWidth = 1
        goBack.background.cornerRadius = 12
        goBack.cornerStyle = .fixed
        goBack.baseForegroundColor = RequestListPalette.slate700
        goBack.attributedTitle = buttonTitle("Go back", weight: .semibold)
        goBackButton.setTitle(nil, for: .normal)
        goBackButton.configuration = goBack

        var reject = UIButton.Configuration.plain()
        reject.background.backgroundColor = RequestListPalette.red700
        reject.background.cornerRadius = 12
        reject.cornerStyle = .fixed
        reject.baseForegroundColor = .white
        reject.attributedTitle = buttonTitle("Reject", weight: .bold)
        rejectButton.setTitle(nil, for: .normal)
        rejectButton.configuration = reject
    }

    private func buttonTitle(_ text: String, weight: UIFont.Weight) -> AttributedString {
        var title = AttributedString(text)
        title.font = UIFont.systemFont(ofSize: 16, weight: weight)
        return title
    }

    // MARK: - Reason field

    private var trimmedReason: String {
        reasonTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func updateCount() {
        reasonCountLabel.text = "\(reasonTextView.text.count)/\(reasonMaxLength)"
        reasonCountLabel.textColor = RequestListPalette.slate500
        reasonPlaceholderLabel.isHidden = !reasonTextView.text.isEmpty
    }

    /// Red border + error line when the reason is missing; otherwise the helper text.
    private func setError(visible: Bool) {
        errorStackView.isHidden = !visible
        helperLabel.isHidden = visible
        updateFieldBorder()
    }

    private func updateFieldBorder() {
        let color: UIColor
        if !errorStackView.isHidden {
            color = RequestListPalette.red600
        } else if reasonTextView.isFirstResponder {
            color = .priorityColor
        } else {
            color = RequestListPalette.slate300
        }
        reasonFieldView.layer.borderColor = color.cgColor
    }

    // MARK: - States (called by RequestListViewController)

    func setLoading(_ loading: Bool) {
        isLoading = loading
        rejectButton.isEnabled = !loading
        goBackButton.isEnabled = !loading
        reasonTextView.isEditable = !loading
    }

    func showFailure(_ message: String) {
        showAlert(message)
    }

    // MARK: - Actions

    @IBAction func goBackTapped(_ sender: Any) {
        view.endEditing(true)
        dismiss(animated: true)
    }

    @IBAction func rejectTapped(_ sender: Any) {
        guard !isLoading else { return }
        let reason = trimmedReason
        guard !reason.isEmpty else {
            setError(visible: true)
            return
        }
        view.endEditing(true)
        onSubmit?(reason)
    }

    @objc private func dimTapped() {
        if reasonTextView.isFirstResponder {
            view.endEditing(true)
        } else if !isLoading {
            dismiss(animated: true)
        }
    }
}

// MARK: - UITextViewDelegate

@available(iOS 16.0, *)
extension VenueRejectPopupViewController: UITextViewDelegate {

    func textViewDidBeginEditing(_ textView: UITextView) {
        updateFieldBorder()
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        updateFieldBorder()
    }

    func textViewDidChange(_ textView: UITextView) {
        updateCount()
        if !errorStackView.isHidden && !trimmedReason.isEmpty {
            setError(visible: false)
        }
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let updated = (textView.text as NSString).replacingCharacters(in: range, with: text)
        return updated.count <= reasonMaxLength
    }
}
