//
//  StudentTimetableVC.swift
//  Vs_GradItCollege
//

import UIKit

class StudentTimetableVC: UIViewController {

    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var captionLbl: UILabel!
    @IBOutlet weak var dayTitleLbl: UILabel!
    @IBOutlet weak var summaryLbl: UILabel!
    @IBOutlet weak var dayCollectionView: UICollectionView!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var noDataLbl: UILabel!

    private let days = TimetableDay.allDays
    private var selectedDayIndex = 0 // Monday by default
    private var timetableList: [StudentTimetable] = []
    private var lastCollectionWidth: CGFloat = 0

    var memberId: String?
    var collegeId: String?
    var courseId: String?
    var yearId: String?
    var semesterId: String?
    var sectionId: String?
    let defaults = UserDefaults.standard

    private var selectedDay: TimetableDay {
        days[selectedDayIndex]
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        memberId = defaults.string(forKey: DefaultsKeys.memberid)
        collegeId = defaults.string(forKey: DefaultsKeys.collegeid)
        courseId = defaults.string(forKey: DefaultsKeys.courseid)
        yearId = defaults.string(forKey: DefaultsKeys.yearid)
        semesterId = defaults.string(forKey: DefaultsKeys.semesterid)
        sectionId = defaults.string(forKey: DefaultsKeys.sectionid)

        setupUI()
        setupCollectionView()
        setupTableView()
        updateHeader()
        getTimetableApi()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Recalculate day cell widths when the available width changes (rotation / different devices).
        if dayCollectionView.bounds.width != lastCollectionWidth {
            lastCollectionWidth = dayCollectionView.bounds.width
            dayCollectionView.collectionViewLayout.invalidateLayout()
        }
    }

    // MARK: Setup

    private func setupUI() {
        view.backgroundColor = TimetableColor.background
        captionLbl.setFont(style: .semibold, size: 14)
        captionLbl.attributedText = TimetableFormatter.kerned("Timetable", kern: 1.5)
        dayTitleLbl.setFont(style: .bold, size: 32)
        dayTitleLbl.adjustsFontSizeToFitWidth = true
        summaryLbl.setFont(style: .regular, size: 15)
        noDataLbl.setFont(style: .regular, size: 15)
        noDataLbl.isHidden = true
    }

    private func setupCollectionView() {
        dayCollectionView.register(UINib(nibName: "TimetableDayCVCell", bundle: nil), forCellWithReuseIdentifier: "TimetableDayCVCell")
        dayCollectionView.delegate = self
        dayCollectionView.dataSource = self
    }

    private func setupTableView() {
        tableview.register(UINib(nibName: "TimetablePeriodTvCell", bundle: nil), forCellReuseIdentifier: "TimetablePeriodTvCell")
        tableview.register(UINib(nibName: "TimetableBreakTvCell", bundle: nil), forCellReuseIdentifier: "TimetableBreakTvCell")
        tableview.delegate = self
        tableview.dataSource = self
        tableview.rowHeight = UITableView.automaticDimension
        tableview.estimatedRowHeight = 120
        tableview.contentInset = UIEdgeInsets(top: 14, left: 0, bottom: 20, right: 0)
    }

    private func updateHeader() {
        dayTitleLbl.text = selectedDay.fullName

        let periodCount = timetableList.filter { !$0.isBreak }.count
        let breakCount = timetableList.filter { $0.isBreak }.count
        var parts: [String] = []
        if periodCount > 0 { parts.append("\(periodCount) \(periodCount == 1 ? "period" : "periods")") }
        if breakCount > 0 { parts.append("\(breakCount) \(breakCount == 1 ? "break" : "breaks")") }
        summaryLbl.text = parts.joined(separator: " · ")
    }

    // MARK: States

    private func showLoadingState() {
        timetableList = []
        noDataLbl.isHidden = true
        tableview.isHidden = false
        tableview.reloadData()
        updateHeader()
    }

    private func showTimetable(_ list: [StudentTimetable]) {
        timetableList = list
        noDataLbl.isHidden = true
        tableview.isHidden = false
        tableview.reloadData()
        updateHeader()
        if !list.isEmpty {
            tableview.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
        }
    }

    private func showMessage(_ message: String) {
        timetableList = []
        noDataLbl.text = message
        noDataLbl.isHidden = false
        tableview.isHidden = true
        tableview.reloadData()
        updateHeader()
    }

    //MARK: Api Call
    func getTimetableApi() {

        let day = selectedDay
        
        let param : [String: String] = [
            
            "colgid": collegeId ?? "",
            "course_id": courseId ?? "",
            "yearid": yearId ?? "",
            "semesterid": semesterId ?? "",
            "sectionid": sectionId ?? "",
            "dayid": "\(day.id)"
        ]

        showLoadingState()

        APiCallManager.shared.callApi(
            url: APIEndpoints.get_timetable_assigned_slots,
            httpMethod: .get,
            isBaseUrl: true,
            queryParam: param,
            requestBody: nil
        ) { [weak self] (result: Result<StudentTimetableResponse, Error>) in

            guard let self = self else { return }
            // Ignore late responses for a day the user has already moved away from.
            guard day.id == self.selectedDay.id else { return }

            switch result {

            case .success(let response):

                let slots = (response.data ?? []).sorted { ($0.order ?? 0) < ($1.order ?? 0) }
                if slots.isEmpty {
                    self.showMessage(response.Message?.timetableNonEmpty ?? "No timetable available for \(day.fullName)")
                } else {
                    self.showTimetable(slots)
                }

            case .failure(let error):

                self.showMessage(error.localizedDescription)
            }
        }
    }
}

// MARK: - Day Selection

extension StudentTimetableVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        days.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TimetableDayCVCell", for: indexPath) as! TimetableDayCVCell
        cell.configure(day: days[indexPath.item], isSelected: indexPath.item == selectedDayIndex)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.item != selectedDayIndex else { return }
        selectedDayIndex = indexPath.item
        collectionView.reloadData()
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
        getTimetableApi()
    }

    /// Fits all seven days across the screen; falls back to scrolling on narrow widths.
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let height = collectionView.bounds.height
        guard let layout = collectionViewLayout as? UICollectionViewFlowLayout else {
            return CGSize(width: 44, height: height)
        }
        let count = CGFloat(days.count)
        let available = collectionView.bounds.width
            - layout.sectionInset.left - layout.sectionInset.right
            - layout.minimumLineSpacing * (count - 1)
        return CGSize(width: max(44, floor(available / count)), height: height)
    }
}

// MARK: - Timetable List

extension StudentTimetableVC: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        timetableList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let slot = timetableList[indexPath.row]

        if slot.isBreak {
            let cell = tableView.dequeueReusableCell(withIdentifier: "TimetableBreakTvCell", for: indexPath) as! TimetableBreakTvCell
            cell.configure(with: slot)
            return cell
        }

        let cell = tableView.dequeueReusableCell(withIdentifier: "TimetablePeriodTvCell", for: indexPath) as! TimetablePeriodTvCell
        cell.configure(with: slot)
        return cell
    }
}
