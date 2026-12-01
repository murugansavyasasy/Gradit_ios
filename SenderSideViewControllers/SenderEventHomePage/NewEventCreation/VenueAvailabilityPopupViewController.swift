//
//  VenueAvailabilityPopupViewController.swift
//  Vs_GradItCollege
//
//  Result popup for the CheckVenueAvailability API: "Venue Available" or "Venue Not Available".
//

import UIKit

@available(iOS 16.0, *)
final class VenueAvailabilityPopupViewController: UIViewController {

    /// Everything the popup displays.
    struct Content {
        let isAvailable: Bool
        let message: String
        let venueName: String
        let dateText: String
        let timeText: String
        let clash: VenueBookedSlot?
        let bookedSlots: [VenueBookedSlot]
    }

    @IBOutlet weak var cardView: UIViewX!
    @IBOutlet weak var iconCircleView: UIViewX!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var venueValueLabel: UILabel!
    @IBOutlet weak var dateValueLabel: UILabel!
    @IBOutlet weak var timeValueLabel: UILabel!
    @IBOutlet weak var clashView: UIViewX!
    @IBOutlet weak var clashTitleLabel: UILabel!
    @IBOutlet weak var clashSlotsStackView: UIStackView!
    @IBOutlet weak var bookedSlotsSectionView: UIStackView!
    @IBOutlet weak var bookedSlotsTitleLabel: UILabel!
    @IBOutlet weak var bookedSlotsStackView: UIStackView!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var primaryButton: UIButton!

    private var content: Content!

    /// Called after the popup closes when the user taps "Select Recipients".
    var onSelectRecipients: (() -> Void)?

    static func make(content: Content) -> VenueAvailabilityPopupViewController {
        let vc = VenueAvailabilityPopupViewController(nibName: nil, bundle: nil)
        vc.content = content
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        return vc
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        configureHeader()
        configureDetails()
        configureSlots()
        configureButtons()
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
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
        if content.isAvailable {
            iconCircleView.backgroundColor = EventFormPalette.emerald100
            iconImageView.image = UIImage(systemName: "checkmark", withConfiguration: symbolConfig)
            iconImageView.tintColor = EventFormPalette.emerald600
            titleLabel.text = "Venue Available"
        } else {
            iconCircleView.backgroundColor = EventFormPalette.rose100
            iconImageView.image = UIImage(systemName: "xmark", withConfiguration: symbolConfig)
            iconImageView.tintColor = EventFormPalette.rose600
            titleLabel.text = "Venue Not Available"
        }
        messageLabel.text = content.message
        messageLabel.isHidden = content.message.isEmpty
    }

    private func configureDetails() {
        venueValueLabel.text = content.venueName
        dateValueLabel.text = content.dateText
        timeValueLabel.text = content.timeText
    }

    /// Clash card and the day's booked slots are only shown when the venue is not available.
    private func configureSlots() {
        setSectionTitle("Clashes with", on: clashTitleLabel, color: EventFormPalette.rose600)
        setSectionTitle("Booked slots on this day", on: bookedSlotsTitleLabel, color: EventFormPalette.slate700)

        if !content.isAvailable, let clash = content.clash {
            clashSlotsStackView.addArrangedSubview(VenueBookedSlotView(slot: clash))
            clashView.isHidden = false
        } else {
            clashView.isHidden = true
        }

        let slots = content.isAvailable ? [] : content.bookedSlots
        for (index, slot) in slots.enumerated() {
            if index > 0 {
                let separator = UIView()
                separator.backgroundColor = EventFormPalette.slate100
                separator.heightAnchor.constraint(equalToConstant: 1).isActive = true
                bookedSlotsStackView.addArrangedSubview(separator)
            }
            bookedSlotsStackView.addArrangedSubview(VenueBookedSlotView(slot: slot))
        }
        bookedSlotsSectionView.isHidden = slots.isEmpty
    }

    private func configureButtons() {
        var cancelConfig = UIButton.Configuration.plain()
        cancelConfig.background.backgroundColor = EventFormPalette.slate100
        cancelConfig.background.strokeColor = EventFormPalette.slate300
        cancelConfig.background.strokeWidth = 1
        cancelConfig.background.cornerRadius = 14
        cancelConfig.cornerStyle = .fixed
        cancelConfig.baseForegroundColor = EventFormPalette.slate700
        cancelConfig.attributedTitle = buttonTitle("Cancel")
        applyConfiguration(cancelConfig, to: cancelButton)

        var primaryConfig = UIButton.Configuration.plain()
        primaryConfig.background.backgroundColor = EventFormPalette.emerald500
        primaryConfig.background.cornerRadius = 14
        primaryConfig.cornerStyle = .fixed
        primaryConfig.baseForegroundColor = .white
        primaryConfig.attributedTitle = buttonTitle(content.isAvailable ? "Select Recipients" : "OK")
        applyConfiguration(primaryConfig, to: primaryButton)

        // Not available: a single full-width "OK".
        cancelButton.isHidden = !content.isAvailable
    }

    /// A title set on the button in the XIB overrides the configuration's title, so clear it first.
    private func applyConfiguration(_ config: UIButton.Configuration, to button: UIButton) {
        button.setTitle(nil, for: .normal)
        button.configuration = config
    }

    private func buttonTitle(_ text: String) -> AttributedString {
        var title = AttributedString(text)
        title.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        return title
    }

    private func setSectionTitle(_ text: String, on label: UILabel, color: UIColor) {
        label.attributedText = NSAttributedString(string: text.uppercased(), attributes: [
            .font: UIFont.systemFont(ofSize: 12, weight: .bold),
            .foregroundColor: color,
            .kern: 1.2
        ])
    }

    // MARK: - Actions

    @IBAction func cancelTapped(_ sender: Any) {
        dismiss(animated: true)
    }

    @IBAction func primaryTapped(_ sender: Any) {
        let proceed = content.isAvailable ? onSelectRecipients : nil
        dismiss(animated: true) {
            proceed?()
        }
    }
}
