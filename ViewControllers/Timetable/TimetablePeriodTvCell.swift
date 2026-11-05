//
//  TimetablePeriodTvCell.swift
//  Vs_GradItCollege
//

import UIKit

/// Regular period card (`hour_type == "1"`).
class TimetablePeriodTvCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var startTimeLbl: UILabel!
    @IBOutlet weak var endTimeLbl: UILabel!
    @IBOutlet weak var accentBarView: UIView!
    @IBOutlet weak var infoStackView: UIStackView!
    @IBOutlet weak var periodNameLbl: UILabel!
    @IBOutlet weak var durationLbl: UILabel!
    @IBOutlet weak var subjectLbl: UILabel!
    @IBOutlet weak var staffStackView: UIStackView!
    @IBOutlet weak var staffIconImg: UIImageView!
    @IBOutlet weak var staffLbl: UILabel!
    @IBOutlet weak var facultyStackView: UIStackView!
    @IBOutlet weak var facultyIconImg: UIImageView!
    @IBOutlet weak var facultyLbl: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear

        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = TimetableColor.border.cgColor
        accentBarView.layer.cornerRadius = 2

        startTimeLbl.setFont(style: .bold, size: 18)
        endTimeLbl.setFont(style: .regular, size: 15)
        periodNameLbl.setFont(style: .bold, size: 13)
        durationLbl.setFont(style: .regular, size: 14)
        subjectLbl.setFont(style: .semibold, size: 19)
        staffLbl.setFont(style: .regular, size: 15)
        facultyLbl.setFont(style: .regular, size: 15)

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .regular)
        staffIconImg.image = UIImage(systemName: "person", withConfiguration: iconConfig)
        facultyIconImg.image = UIImage(systemName: "person", withConfiguration: iconConfig)

        infoStackView.setCustomSpacing(6, after: subjectLbl)
    }

    func configure(with slot: StudentTimetable) {
        startTimeLbl.text = TimetableFormatter.displayTime(slot.start_time)
        endTimeLbl.text = TimetableFormatter.displayTime(slot.end_time)
        periodNameLbl.attributedText = TimetableFormatter.kerned((slot.name ?? "").uppercased(), kern: 1)
        durationLbl.text = TimetableFormatter.displayDuration(slot.duration)
        subjectLbl.text = slot.subject_name?.timetableNonEmpty ?? "-"

        // Staff / faculty rows are only shown when the API sends a value.
        let staff = slot.staff_name?.timetableNonEmpty
        staffLbl.text = staff
        staffStackView.isHidden = staff == nil

        let faculty = slot.facalty_name?.timetableNonEmpty
        facultyLbl.text = faculty
        facultyStackView.isHidden = faculty == nil
    }
}
