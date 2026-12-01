//
//  CustomizeTextInputCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Body of the "Professional Summary" (multi line) and "Career Role" (single line) sections.
class CustomizeTextInputCell: UITableViewCell, UITextViewDelegate {

    @IBOutlet weak var CardView: ResumeCardView!
    @IBOutlet weak var TitleLbl: UILabel!
    @IBOutlet weak var InputTF: UITextField!
    @IBOutlet weak var InputTV: UITextView!
    @IBOutlet weak var HelpLbl: UILabel!

    var onTextChanged: ((String) -> Void)?
    var onHeightChange: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        CardView.position = .bottom

        TitleLbl.setFont(style: .medium, size: 13)
        TitleLbl.textColor = ResumeColor.text2
        HelpLbl.setFont(style: .regular, size: 12)
        HelpLbl.textColor = ResumeColor.muted

        InputTF.applyResumeFieldStyle()
        InputTF.setResumeLeftPadding()
        InputTF.font = UIFont(name: "Poppins-Regular", size: 15)
        InputTF.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)

        InputTV.applyResumeFieldStyle()
        InputTV.font = UIFont(name: "Poppins-Regular", size: 14)
        InputTV.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        InputTV.isScrollEnabled = false
        InputTV.delegate = self
    }

    /// - Parameters:
    ///   - isMultiline: true shows the text view (summary), false shows the text field (role).
    func configure(title: String, text: String?, isMultiline: Bool, help: String?) {
        TitleLbl.text = title
        InputTF.isHidden = isMultiline
        InputTV.isHidden = !isMultiline
        if isMultiline {
            InputTV.text = text
        } else {
            InputTF.text = text
        }
        HelpLbl.text = help
        HelpLbl.isHidden = (help ?? "").isEmpty
    }

    @objc private func textFieldChanged() {
        onTextChanged?(InputTF.text ?? "")
    }

    func textViewDidChange(_ textView: UITextView) {
        onTextChanged?(textView.text)
        onHeightChange?()
    }
}
