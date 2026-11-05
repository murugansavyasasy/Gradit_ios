//
//  DeviceListTvCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Card row for a signed-in device with a "Remove" action.
class DeviceListTvCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconBgView: UIView!
    @IBOutlet weak var deviceIconImg: UIImageView!
    @IBOutlet weak var deviceNameLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var removeBtn: UIButton!

    var onRemove: (() -> Void)?

    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy, hh:mm a"
        return formatter
    }()

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 16
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.systemGray4.cgColor

        iconBgView.backgroundColor = .systemGray6
        iconBgView.layer.cornerRadius = 12
        deviceIconImg.tintColor = .systemGray

        deviceNameLbl.font = .systemFont(ofSize: 17, weight: .medium)
        deviceNameLbl.textColor = .label
        dateLbl.font = .systemFont(ofSize: 13)
        dateLbl.textColor = .secondaryLabel

        removeBtn.setTitle("Remove", for: .normal)
        removeBtn.setTitleColor(.systemRed, for: .normal)
        removeBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        removeBtn.backgroundColor = UIColor.systemRed.withAlphaComponent(0.08)
        removeBtn.layer.cornerRadius = 8
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onRemove = nil
    }

    func configure(with device: DeviceModel) {
        deviceNameLbl.text = device.devicename

        let name = device.devicename.lowercased()
        let symbol = name.contains("ipad") ? "ipad" : (name.contains("mac") ? "laptopcomputer" : "iphone")
        deviceIconImg.image = UIImage(systemName: symbol)

        dateLbl.text = Self.displayDate(device.lastActiveAt) ?? Self.displayDate(device.createdAt) ?? device.createdAt

        // The device currently in use can't remove itself.
        let isCurrent = device.isCurrentDevice == true
        removeBtn.isHidden = isCurrent
        if isCurrent {
            dateLbl.text = "This device"
        }
    }

    private static func displayDate(_ value: String) -> String? {
        guard let date = isoFormatter.date(from: value) else { return nil }
        return displayFormatter.string(from: date)
    }

    @IBAction func removeBtnAct(_ sender: Any) {
        onRemove?()
    }
}
