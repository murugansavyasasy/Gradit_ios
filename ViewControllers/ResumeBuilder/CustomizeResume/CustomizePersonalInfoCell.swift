//
//  CustomizePersonalInfoCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Body of the "Personal Information" section: profile photo toggle + basic details.
class CustomizePersonalInfoCell: UITableViewCell, UITextViewDelegate {

    enum Field {
        case name, email, phone, address
    }

    @IBOutlet weak var CardView: ResumeCardView!
    @IBOutlet weak var AvatarView: UIView!
    @IBOutlet weak var InitialsLbl: UILabel!
    @IBOutlet weak var ProfileImg: UIImageView!
    @IBOutlet weak var EmptyAvatarImg: UIImageView!
    @IBOutlet weak var PhotoPanel: UIView!
    @IBOutlet weak var IncludePhotoLbl: UILabel!
    @IBOutlet weak var PhotoSwitch: UISwitch!
    @IBOutlet weak var StatusIcon: UIImageView!
    @IBOutlet weak var StatusLbl: UILabel!
    @IBOutlet weak var HintLbl: UILabel!
    @IBOutlet weak var NameTitleLbl: UILabel!
    @IBOutlet weak var NameTF: UITextField!
    @IBOutlet weak var EmailTitleLbl: UILabel!
    @IBOutlet weak var EmailTF: UITextField!
    @IBOutlet weak var PhoneTitleLbl: UILabel!
    @IBOutlet weak var PhoneTF: UITextField!
    @IBOutlet weak var AddressTitleLbl: UILabel!
    @IBOutlet weak var AddressTV: UITextView!

    var onPhotoToggled: ((Bool) -> Void)?
    var onFieldChanged: ((Field, String) -> Void)?
    var onHeightChange: (() -> Void)?

    private let dashedBorder = CAShapeLayer()
    private var hasPhoto = false

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        CardView.position = .bottom

        AvatarView.layer.cornerRadius = 36
        AvatarView.clipsToBounds = true
        AvatarView.layer.borderWidth = 2
        InitialsLbl.setFont(style: .semibold, size: 24)
        InitialsLbl.textColor = ResumeColor.accent
        ProfileImg.contentMode = .scaleAspectFill
        EmptyAvatarImg.tintColor = ResumeColor.hiddenTitle

        dashedBorder.strokeColor = UIColor.systemGray3.cgColor
        dashedBorder.fillColor = UIColor.clear.cgColor
        dashedBorder.lineWidth = 1.5
        dashedBorder.lineDashPattern = [4, 3]
        AvatarView.layer.addSublayer(dashedBorder)

        PhotoPanel.backgroundColor = ResumeColor.panelBg
        PhotoPanel.layer.cornerRadius = 12
        IncludePhotoLbl.setFont(style: .medium, size: 14)
        PhotoSwitch.onTintColor = ResumeColor.accent
        StatusLbl.setFont(style: .regular, size: 12)
        HintLbl.setFont(style: .regular, size: 12)
        HintLbl.textColor = ResumeColor.muted

        [NameTitleLbl, EmailTitleLbl, PhoneTitleLbl, AddressTitleLbl].forEach {
            $0?.setFont(style: .medium, size: 13)
            $0?.textColor = ResumeColor.text2
        }
        [NameTF, EmailTF, PhoneTF].forEach {
            $0?.applyResumeFieldStyle()
            $0?.setResumeLeftPadding()
            $0?.font = UIFont(name: "Poppins-Regular", size: 15)
            $0?.addTarget(self, action: #selector(textChanged(_:)), for: .editingChanged)
        }
        AddressTV.applyResumeFieldStyle()
        AddressTV.font = UIFont(name: "Poppins-Regular", size: 15)
        AddressTV.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        AddressTV.isScrollEnabled = false
        AddressTV.delegate = self
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        dashedBorder.frame = AvatarView.bounds
        dashedBorder.path = UIBezierPath(ovalIn: AvatarView.bounds.insetBy(dx: 0.75, dy: 0.75)).cgPath
    }

    func configure(name: String?, email: String?, phone: String?, address: String?, photoPath: String?, includePhoto: Bool) {
        NameTF.text = name
        EmailTF.text = email
        PhoneTF.text = phone
        AddressTV.text = address

        let path = photoPath?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        hasPhoto = !path.isEmpty
        let isOn = hasPhoto && includePhoto

        InitialsLbl.text = Self.initials(from: name)
        InitialsLbl.isHidden = !hasPhoto
        EmptyAvatarImg.isHidden = hasPhoto
        ProfileImg.isHidden = !hasPhoto
        dashedBorder.isHidden = hasPhoto
        if hasPhoto {
            // Initials stay visible behind the photo until (or if) it fails to load
            ProfileImg.sd_setImage(with: URL(string: path), placeholderImage: nil)
            AvatarView.backgroundColor = UIColor(red: 0.906, green: 0.898, blue: 0.984, alpha: 1)
        } else {
            ProfileImg.sd_cancelCurrentImageLoad()
            ProfileImg.image = nil
            AvatarView.backgroundColor = UIColor(red: 0.961, green: 0.961, blue: 0.973, alpha: 1)
        }

        PhotoSwitch.isEnabled = hasPhoto
        PhotoSwitch.isOn = isOn
        updatePhotoStatus(isOn: isOn)
    }

    private func updatePhotoStatus(isOn: Bool) {
        AvatarView.layer.borderColor = (isOn ? ResumeColor.accent : UIColor.white).cgColor
        AvatarView.layer.borderWidth = hasPhoto ? 2 : 0
        HintLbl.isHidden = hasPhoto

        if isOn {
            StatusIcon.image = UIImage(systemName: "checkmark.circle.fill")
            StatusIcon.tintColor = .systemGreen
            StatusLbl.text = "Photo selected"
            StatusLbl.textColor = ResumeColor.ok
        } else if hasPhoto {
            StatusIcon.image = UIImage(systemName: "minus.circle")
            StatusIcon.tintColor = .systemOrange
            StatusLbl.text = "Photo not selected"
            StatusLbl.textColor = ResumeColor.muted
        } else {
            StatusIcon.image = UIImage(systemName: "exclamationmark.circle.fill")
            StatusIcon.tintColor = .systemOrange
            StatusLbl.text = "No photo uploaded"
            StatusLbl.textColor = UIColor(red: 0.706, green: 0.325, blue: 0.039, alpha: 1)
        }
    }

    static func initials(from name: String?) -> String {
        let words = (name ?? "").split(whereSeparator: { $0.isWhitespace }).prefix(2)
        return words.compactMap { $0.first.map { String($0).uppercased() } }.joined()
    }

    @IBAction func PhotoSwitchAct(_ sender: UISwitch) {
        guard hasPhoto else { return }
        updatePhotoStatus(isOn: sender.isOn)
        onPhotoToggled?(sender.isOn)
    }

    @objc private func textChanged(_ sender: UITextField) {
        let text = sender.text ?? ""
        switch sender {
        case NameTF:
            onFieldChanged?(.name, text)
            InitialsLbl.text = Self.initials(from: text)
        case EmailTF:
            onFieldChanged?(.email, text)
        case PhoneTF:
            onFieldChanged?(.phone, text)
        default:
            break
        }
    }

    func textViewDidChange(_ textView: UITextView) {
        onFieldChanged?(.address, textView.text)
        onHeightChange?()
    }
}
