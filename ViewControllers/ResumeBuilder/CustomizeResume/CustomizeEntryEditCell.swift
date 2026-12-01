//
//  CustomizeEntryEditCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Editable entry card used by the Internship, Certifications and Projects sections.
/// The header (checkbox + title) selects the entry, the fields below edit it.
class CustomizeEntryEditCell: UITableViewCell, UITextViewDelegate, UITextFieldDelegate {

    enum Kind {
        case internship, certification, project
    }

    enum Field {
        case title, designation, company, from, to, description
    }

    @IBOutlet weak var CardView: ResumeCardView!
    @IBOutlet weak var EntryView: UIView!
    @IBOutlet weak var CheckImg: UIImageView!
    @IBOutlet weak var EntryTitleLbl: UILabel!
    @IBOutlet weak var EntrySubLbl: UILabel!
    @IBOutlet weak var HeaderBtn: UIButton!
    @IBOutlet weak var InternGridStack: UIStackView!
    @IBOutlet weak var DesignationLbl: UILabel!
    @IBOutlet weak var DesignationTF: UITextField!
    @IBOutlet weak var CompanyLbl: UILabel!
    @IBOutlet weak var CompanyTF: UITextField!
    @IBOutlet weak var FromLbl: UILabel!
    @IBOutlet weak var FromTF: UITextField!
    @IBOutlet weak var ToLbl: UILabel!
    @IBOutlet weak var ToTF: UITextField!
    @IBOutlet weak var TitleFieldStack: UIStackView!
    @IBOutlet weak var TitleFieldLbl: UILabel!
    @IBOutlet weak var TitleTF: UITextField!
    @IBOutlet weak var DescHeaderStack: UIStackView!
    @IBOutlet weak var DescLbl: UILabel!
    @IBOutlet weak var DescTV: UITextView!
    @IBOutlet weak var MainStack: UIStackView!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!

    var onToggle: (() -> Void)?
    var onFieldChanged: ((Field, String) -> Void)?
    /// true = From date, false = To date
    var onDateTapped: ((Bool) -> Void)?
    var onHeightChange: (() -> Void)?


    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear

        EntryView.layer.cornerRadius = 12
        EntryView.layer.borderWidth = 1
        EntryView.layer.borderColor = ResumeColor.line.cgColor
        EntryView.backgroundColor = ResumeColor.entryBg

        CheckImg.tintColor = ResumeColor.accent
        EntryTitleLbl.setFont(style: .semibold, size: 15)
        EntrySubLbl.setFont(style: .regular, size: 13)
        EntrySubLbl.textColor = ResumeColor.muted

        [DesignationLbl, CompanyLbl, FromLbl, ToLbl, TitleFieldLbl, DescLbl].forEach {
            $0?.setFont(style: .medium, size: 13)
            $0?.textColor = ResumeColor.text2
        }
        [DesignationTF, CompanyTF, TitleTF].forEach {
            $0?.setResumeLeftPadding()
            $0?.addTarget(self, action: #selector(textChanged(_:)), for: .editingChanged)
        }
        [FromTF, ToTF].forEach {
            $0?.setResumeLeftPadding(icon: "calendar")
            $0?.delegate = self
        }
        [DesignationTF, CompanyTF, TitleTF, FromTF, ToTF].forEach {
            $0?.applyResumeFieldStyle()
            $0?.font = UIFont(name: "Poppins-Regular", size: 14)
        }

        DescTV.applyResumeFieldStyle()
        DescTV.font = UIFont(name: "Poppins-Regular", size: 14)
        DescTV.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        DescTV.isScrollEnabled = false
        DescTV.delegate = self

        MainStack.setCustomSpacing(6, after: DescHeaderStack)
    }

    /// - Parameters:
    ///   - title: designation (internship), course name (certification) or project title.
    ///   - subtitle: certification "institute · duration"; internship shows the company name instead.
    func configure(kind: Kind, title: String?, subtitle: String?, company: String? = nil, from: String? = nil, to: String? = nil, description: String?, isSelected: Bool, isFirst: Bool, isLast: Bool) {
        InternGridStack.isHidden = kind != .internship
        TitleFieldStack.isHidden = kind == .internship
        TitleFieldLbl.text = kind == .certification ? "Course name" : "Project title"

        EntryTitleLbl.text = title
        if kind == .internship {
            DesignationTF.text = title
            CompanyTF.text = company
            FromTF.text = from
            ToTF.text = to
            EntrySubLbl.text = company
        } else {
            TitleTF.text = title
            EntrySubLbl.text = subtitle
        }
        EntrySubLbl.isHidden = (EntrySubLbl.text ?? "").isEmpty
        DescTV.text = description

        CheckImg.image = .resumeCheckbox(isSelected)
        HeaderBtn.accessibilityLabel = title
        HeaderBtn.accessibilityTraits = isSelected ? [.button, .selected] : .button

        CardView.position = isLast ? .bottom : .middle
        topConstraint.constant = isFirst ? 14 : 10
        bottomConstraint.constant = isLast ? 14 : 0
    }

    @IBAction func HeaderAct(_ sender: Any) {
        onToggle?()
    }

    @objc private func textChanged(_ sender: UITextField) {
        let text = sender.text ?? ""
        switch sender {
        case DesignationTF:
            EntryTitleLbl.text = text
            onFieldChanged?(.designation, text)
        case CompanyTF:
            EntrySubLbl.text = text
            EntrySubLbl.isHidden = text.isEmpty
            onFieldChanged?(.company, text)
        case TitleTF:
            EntryTitleLbl.text = text
            onFieldChanged?(.title, text)
        default:
            break
        }
    }

    // From / To open the date picker instead of the keyboard
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == FromTF || textField == ToTF {
            endEditing(true)
            onDateTapped?(textField == FromTF)
            return false
        }
        return true
    }

    func textViewDidChange(_ textView: UITextView) {
        onFieldChanged?(.description, textView.text)
        onHeightChange?()
    }
}
