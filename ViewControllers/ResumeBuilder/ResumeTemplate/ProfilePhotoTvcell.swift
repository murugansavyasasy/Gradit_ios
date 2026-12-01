//
//  ProfilePhotoTvcell.swift
//  Vs_GradItCollege
//

import UIKit

/// "Personal information" row of the Build My Resume screen.
/// Shows the student's profile photo with a checkbox to include it in the resume.
/// When no photo is uploaded, the checkbox is disabled and an "Upload photo" link is shown.
class ProfilePhotoTvcell: UITableViewCell {

    static let identifier = "ProfilePhotoTvcell"

    var onSelectionChanged: ((Bool) -> Void)?
    var onUploadTapped: (() -> Void)?

    private let titleLbl = UILabel()
    private let checkBtn = UIButton(type: .system)
    private let profileImg = UIImageView()
    private let photoTitleLbl = UILabel()
    private let statusIcon = UIImageView()
    private let statusLbl = UILabel()
    private let hintLbl = UILabel()
    private let uploadBtn = UIButton(type: .system)
    private let dashedBorder = CAShapeLayer()

    private var isPhotoSelected = false
    private var hasPhoto = false

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        profileImg.layer.cornerRadius = profileImg.bounds.width / 2
        dashedBorder.frame = profileImg.bounds
        dashedBorder.path = UIBezierPath(ovalIn: profileImg.bounds.insetBy(dx: 0.5, dy: 0.5)).cgPath
    }

    private func setupUI() {
        selectionStyle = .none

        titleLbl.text = "Personal information"
        titleLbl.setFont(style: .semibold, size: FontSize.title)

        checkBtn.addTarget(self, action: #selector(checkTapped), for: .touchUpInside)

        profileImg.contentMode = .scaleAspectFill
        profileImg.clipsToBounds = true
        profileImg.tintColor = .systemGray
        dashedBorder.strokeColor = UIColor.systemGray3.cgColor
        dashedBorder.fillColor = UIColor.clear.cgColor
        dashedBorder.lineWidth = 1
        dashedBorder.lineDashPattern = [3, 3]
        profileImg.layer.addSublayer(dashedBorder)

        photoTitleLbl.text = "Profile photo"
        photoTitleLbl.setFont(style: .regular, size: FontSize.header)

        statusIcon.contentMode = .scaleAspectFit
        statusLbl.setFont(style: .regular, size: FontSize.body)

        hintLbl.text = "Upload a photo to include it in your resume."
        hintLbl.textColor = .darkGray
        hintLbl.numberOfLines = 0
        hintLbl.setFont(style: .regular, size: FontSize.body)

        uploadBtn.setTitle("+ Upload photo", for: .normal)
        uploadBtn.setTitleColor(UIColor(named: "IndigoColour"), for: .normal)
        uploadBtn.setTitleFont(style: .medium, size: FontSize.title)
        uploadBtn.contentHorizontalAlignment = .leading
        uploadBtn.addTarget(self, action: #selector(uploadTapped), for: .touchUpInside)

        // Status line: icon + text
        let statusStack = UIStackView(arrangedSubviews: [statusIcon, statusLbl])
        statusStack.axis = .horizontal
        statusStack.spacing = 5
        statusStack.alignment = .center

        let infoStack = UIStackView(arrangedSubviews: [photoTitleLbl, statusStack, hintLbl, uploadBtn])
        infoStack.axis = .vertical
        infoStack.spacing = 2
        infoStack.alignment = .leading
        infoStack.setCustomSpacing(10, after: hintLbl)

        [titleLbl, checkBtn, profileImg, infoStack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            titleLbl.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            titleLbl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLbl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            checkBtn.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
            checkBtn.centerYAnchor.constraint(equalTo: profileImg.centerYAnchor),
            checkBtn.widthAnchor.constraint(equalToConstant: 30),
            checkBtn.heightAnchor.constraint(equalToConstant: 30),

            profileImg.leadingAnchor.constraint(equalTo: checkBtn.trailingAnchor, constant: 8),
            profileImg.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 12),
            profileImg.widthAnchor.constraint(equalToConstant: 50),
            profileImg.heightAnchor.constraint(equalToConstant: 50),
            profileImg.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -15),

            statusIcon.widthAnchor.constraint(equalToConstant: 14),
            statusIcon.heightAnchor.constraint(equalToConstant: 14),

            infoStack.leadingAnchor.constraint(equalTo: profileImg.trailingAnchor, constant: 15),
            infoStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            infoStack.topAnchor.constraint(equalTo: profileImg.topAnchor),
            infoStack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -15)
        ])
    }

    /// - Parameters:
    ///   - imagePath: Remote URL of the profile photo (nil / empty when not uploaded).
    ///   - isSelected: Whether the photo is currently included in the resume.
    func configure(imagePath: String?, isSelected: Bool) {
        let path = imagePath?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        hasPhoto = !path.isEmpty
        isPhotoSelected = hasPhoto && isSelected

        if hasPhoto {
            profileImg.contentMode = .scaleAspectFill
            profileImg.sd_setImage(with: URL(string: path), placeholderImage: UIImage(systemName: "person.circle.fill"))
            profileImg.backgroundColor = .clear
            dashedBorder.isHidden = true
            // Selected / not selected status is set in updateCheckBox()
        } else {
            profileImg.sd_cancelCurrentImageLoad()
            profileImg.image = UIImage(systemName: "person")?
                .withConfiguration(UIImage.SymbolConfiguration(pointSize: 14, weight: .light))
            profileImg.contentMode = .center
            profileImg.backgroundColor = .systemGray6
            dashedBorder.isHidden = false

            statusIcon.image = UIImage(systemName: "exclamationmark.circle.fill")
            statusIcon.tintColor = .systemOrange
            statusLbl.text = "No photo uploaded"
            statusLbl.textColor = .systemOrange
        }

        hintLbl.isHidden = hasPhoto
        // Upload is hidden in all states for now (was: uploadBtn.isHidden = hasPhoto)
        uploadBtn.isHidden = true
        checkBtn.isEnabled = hasPhoto
        updateCheckBox()
    }

    private func updateCheckBox() {
        checkBtn.setImage(UIImage(systemName: isPhotoSelected ? "checkmark.square" : "square"), for: .normal)
        checkBtn.tintColor = isPhotoSelected ? UIColor(named: "IndigoColour") : .systemGray4

        // Without a photo, keep the "No photo uploaded" status set in configure()
        guard hasPhoto else { return }
        if isPhotoSelected {
            statusIcon.image = UIImage(systemName: "checkmark.circle.fill")
            statusIcon.tintColor = .systemGreen
            statusLbl.text = "Photo selected"
            statusLbl.textColor = .systemGreen
        }else{
            statusIcon.image = UIImage(systemName: "minus.circle")
            statusIcon.tintColor = .systemOrange
            statusLbl.text = "Photo not selected"
            statusLbl.textColor = .darkGray
        }
    }

    @objc private func checkTapped() {
        guard hasPhoto else { return }
        isPhotoSelected.toggle()
        updateCheckBox()
        onSelectionChanged?(isPhotoSelected)
    }

    @objc private func uploadTapped() {
        onUploadTapped?()
    }
}
