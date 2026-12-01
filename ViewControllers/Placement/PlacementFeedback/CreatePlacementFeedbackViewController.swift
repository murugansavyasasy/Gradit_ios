//
//  CreatePlacementFeedbackViewController.swift
//  Vs_GradItCollege
//
//  Bottom sheet to post a new placement feedback (POST student/feedback/add).
//  Presented by PlacementFeedbackViewController; `onFeedbackAdded` returns the created item.
//  Layout lives in CreatePlacementFeedbackViewController.xib; colours and icons are applied here.
//

import UIKit

final class CreatePlacementFeedbackViewController: UIViewController {

    @IBOutlet weak var contentStackView: UIStackView!
    @IBOutlet weak var headerStackView: UIStackView!
    @IBOutlet weak var iconContainerView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var eyebrowLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var topicTitleLabel: UILabel!
    @IBOutlet weak var topicTextField: UITextField!
    @IBOutlet weak var feedbackTitleLabel: UILabel!
    @IBOutlet weak var feedbackFieldView: UIView!
    @IBOutlet weak var feedbackTextView: UITextView!
    @IBOutlet weak var feedbackPlaceholderLabel: UILabel!
    @IBOutlet weak var submitButton: UIButton!

    /// Called after the sheet is dismissed with the feedback returned by the API.
    var onFeedbackAdded: ((PlacementFeedback) -> Void)?

    /// Logged-in student's member id, sent as `studentId`.
    private var studentId = 0

    init() {
        super.init(nibName: nil, bundle: nil)
        configureSheet()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureSheet()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light

        studentId = Int(UserDefaults.standard.string(forKey: DefaultsKeys.memberid) ?? "") ?? 0

        setupViews()

        // Keep the form above the keyboard.
        contentStackView.bottomAnchor.constraint(lessThanOrEqualTo: view.keyboardLayoutGuide.topAnchor,
                                                 constant: -16).isActive = true

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    // MARK: - Sheet

    private func configureSheet() {
        modalPresentationStyle = .pageSheet
        guard let sheet = sheetPresentationController else { return }
        sheet.detents = [.custom(identifier: .init("placementFeedback")) { [weak self] context in
            self?.fittingSheetHeight() ?? context.maximumDetentValue
        }]
        sheet.prefersGrabberVisible = true
        sheet.preferredCornerRadius = 24
    }

    /// Height of the form, so the sheet hugs its content like the design.
    private func fittingSheetHeight() -> CGFloat {
        loadViewIfNeeded()
        let width = presentingViewController?.view.bounds.width ?? view.bounds.width
        let target = CGSize(width: width - 40, height: UIView.layoutFittingCompressedSize.height)
        let height = contentStackView.systemLayoutSizeFitting(target,
                                                              withHorizontalFittingPriority: .required,
                                                              verticalFittingPriority: .fittingSizeLevel).height
        // 30 top padding (room for the grabber) + 16 bottom padding; the detent already excludes the bottom safe area.
        return height + 46
    }

    // MARK: - Setup

    private func setupViews() {
        view.backgroundColor = .white

        iconContainerView.backgroundColor = PlacementFeedbackPalette.orange50
        iconContainerView.layer.cornerRadius = 12
        iconImageView.image = UIImage(systemName: "bubble.left",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .medium))
        iconImageView.tintColor = PlacementFeedbackPalette.orange700

        eyebrowLabel.attributedText = NSAttributedString(
            string: eyebrowLabel.text ?? "",
            attributes: [.kern: 0.8,
                         .font: eyebrowLabel.font as Any,
                         .foregroundColor: PlacementFeedbackPalette.textMuted]
        )
        titleLabel.textColor = PlacementFeedbackPalette.navy

        closeButton.setImage(UIImage(systemName: "chevron.down",
                                     withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)),
                             for: .normal)
        closeButton.tintColor = PlacementFeedbackPalette.textPrimary
        closeButton.backgroundColor = PlacementFeedbackPalette.closeBackground
        closeButton.layer.cornerRadius = 22
        closeButton.accessibilityLabel = "Close"

        topicTitleLabel.textColor = PlacementFeedbackPalette.textBody
        feedbackTitleLabel.textColor = PlacementFeedbackPalette.textBody

        topicTextField.textColor = PlacementFeedbackPalette.textPrimary
        styleInput(topicTextField)
        topicTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        topicTextField.leftViewMode = .always
        topicTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        topicTextField.rightViewMode = .always

        styleInput(feedbackFieldView)
        feedbackTextView.textColor = PlacementFeedbackPalette.textPrimary
        feedbackTextView.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        feedbackPlaceholderLabel.textColor = .placeholderText

        submitButton.backgroundColor = PlacementFeedbackPalette.navy
        submitButton.layer.cornerRadius = 12

        contentStackView.setCustomSpacing(22, after: headerStackView)
        contentStackView.setCustomSpacing(18, after: topicTextField)
        contentStackView.setCustomSpacing(26, after: feedbackFieldView)
    }

    private func styleInput(_ input: UIView) {
        input.backgroundColor = PlacementFeedbackPalette.inputBackground
        input.layer.cornerRadius = 12
        input.layer.borderWidth = 1
        input.layer.borderColor = PlacementFeedbackPalette.inputBorder.cgColor
    }

    // MARK: - Actions

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @IBAction func closeTapped(_ sender: Any) {
        dismiss(animated: true)
    }

    @IBAction func submitTapped(_ sender: Any) {
        view.endEditing(true)

        guard let topic = topicTextField.text.nonEmpty else {
            showAlert("Please enter a topic.")
            return
        }
        guard let message = feedbackTextView.text.nonEmpty else {
            showAlert("Please enter your feedback.")
            return
        }
        addFeedbackApi(topic: topic, message: message)
    }

    // MARK: - Api Call

    func addFeedbackApi(topic: String, message: String) {

        let body = PlacementFeedbackAddModel(studentId: studentId, topic: topic, message: message)

        submitButton.isEnabled = false
        APiCallManager.shared.callApi(
            url: APIEndpoints.placementFeedbackAdd,
            httpMethod: .post,
            isBaseUrl: false,
            queryParam: nil,
            requestBody: body
        ) { [weak self] (result: Result<PlacementFeedbackAddResponse, Error>) in

            guard let self = self else { return }
            self.submitButton.isEnabled = true

            switch result {

            case .success(let response):
                guard response.status == true, let feedback = response.data else {
                    self.showAlert(response.message.nonEmpty ?? "Unable to send your feedback. Please try again.")
                    return
                }
                let onFeedbackAdded = self.onFeedbackAdded
                self.dismiss(animated: true) {
                    onFeedbackAdded?(feedback)
                }

            case .failure(let error):
                print(error.localizedDescription)
                self.showAlert("Unable to send your feedback. Please check your connection and try again.")
            }
        }
    }
}

// MARK: - UITextFieldDelegate

extension CreatePlacementFeedbackViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        feedbackTextView.becomeFirstResponder()
        return true
    }
}

// MARK: - UITextViewDelegate

extension CreatePlacementFeedbackViewController: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        feedbackPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}
