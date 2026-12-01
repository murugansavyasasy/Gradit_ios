//
//  CustomizeResumeVC.swift
//  Vs_GradItCollege
//

import UIKit

/// "Customize Your Resume" screen.
/// Shows the AI generated content from resume/generate-content, lets the student edit it,
/// choose which sections / entries appear, then either regenerate with AI or apply it to a template.
class CustomizeResumeVC: UIViewController {

    @IBOutlet weak var BackView: UIView!
    @IBOutlet weak var BackBtn: UIButton!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var FooterView: UIView!
    @IBOutlet weak var FooterLineView: UIView!
    @IBOutlet weak var CancelBtn: UIButton!
    @IBOutlet weak var RegenerateBtn: UIButton!
    @IBOutlet weak var ApplyBtn: UIButton!

    // Top-level views in the xib, used as the table header / footer (kept strong)
    @IBOutlet var TableHeaderView: UIView!
    @IBOutlet weak var IntroLbl: UILabel!
    @IBOutlet weak var BannerView: UIView!
    @IBOutlet weak var BannerTitleLbl: UILabel!
    @IBOutlet weak var BannerNoteLbl: UILabel!
    @IBOutlet var TableFooterView: UIView!
    @IBOutlet weak var NoteView: UIView!
    @IBOutlet weak var NoteTitleLbl: UILabel!
    @IBOutlet weak var RegenIconView: UIView!
    @IBOutlet weak var RegenTitleLbl: UILabel!
    @IBOutlet weak var RegenBodyLbl: UILabel!
    @IBOutlet weak var ApplyIconView: UIView!
    @IBOutlet weak var ApplyTitleLbl: UILabel!
    @IBOutlet weak var ApplyBodyLbl: UILabel!

    /// Details the resume was generated from (generate-content request shape, profile = photo URL).
    var requestContext = ResumeContext()
    /// Template of the resume being edited
    var templateNumber: Int?
    var themeColor: String?
    /// Called with the new PDF url and the details it was created from, before this screen closes.
    var onResumeUpdated: ((String, ResumeContext) -> Void)?

    /// Context returned by resume/generate-content (profile = AI summary, profileImage = photo URL).
    private var context = ResumeContext()
    private var includeProfilePhoto = true
    private let memberId = UserDefaults.standard.string(forKey: DefaultsKeys.memberid) ?? ""
    private let collegeId = UserDefaults.standard.string(forKey: DefaultsKeys.collegeid) ?? ""

    // MARK: - Sections

    enum Section {
        case personal, summary, role, education, skills, internship, certifications, projects

        var title: String {
            switch self {
            case .personal: return "Personal Information"
            case .summary: return "Professional Summary"
            case .role: return "Career Role"
            case .education: return "Education"
            case .skills: return "Skills & Interests"
            case .internship: return "Internship Experience"
            case .certifications: return "Certifications"
            case .projects: return "Projects"
            }
        }

        var icon: String {
            switch self {
            case .personal: return "person"
            case .summary: return "sparkles"
            case .role: return "briefcase"
            case .education: return "graduationcap"
            case .skills: return "chevron.left.forwardslash.chevron.right"
            case .internship: return "building.2"
            case .certifications: return "rosette"
            case .projects: return "square.stack.3d.up"
            }
        }

        /// AI written sections show the "AI Enhanced" chip instead of a subtitle
        var isAI: Bool {
            self == .summary || self == .role
        }
    }

    enum ChipGroup: CaseIterable {
        case skills, interests, languages, softSkills

        var title: String {
            switch self {
            case .skills: return "Technical skills"
            case .interests: return "Areas of interest"
            case .languages: return "Languages"
            case .softSkills: return "Soft skills"
            }
        }
    }

    private var sections: [Section] = []
    private var expandedSections: Set<Section> = []
    private var hiddenSections: Set<Section> = []

    // Entries the student unticked (by index) / chips they deselected (by value)
    private var unselectedEducation: Set<Int> = []
    private var unselectedInternships: Set<Int> = []
    private var unselectedCertifications: Set<Int> = []
    private var unselectedProjects: Set<Int> = []
    private var unselectedChips: [ChipGroup: Set<String>] = [:]

    /// Internship row + From / To being edited with the date picker
    private var dateTarget: (index: Int, isFrom: Bool)?

    // MARK: - Data helpers

    private var educations: [EducationalDetail] { context.education ?? [] }
    private var internships: [Internship] { context.internship ?? [] }
    private var certifications: [Certification] { context.certifications ?? [] }
    private var projectList: [projects] { context.projects ?? [] }

    private func chipItems(_ group: ChipGroup) -> [String] {
        switch group {
        case .skills: return context.skills ?? []
        case .interests: return context.areainterest ?? []
        case .languages: return context.languages ?? []
        case .softSkills: return context.softSkill ?? []
        }
    }

    private var chipGroups: [ChipGroup] {
        ChipGroup.allCases.filter { !chipItems($0).isEmpty }
    }

    private var photoPath: String? {
        let path = (context.profileImage ?? requestContext.profile)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return path.isEmpty ? nil : path
    }

    private func isIncluded(_ section: Section) -> Bool {
        !hiddenSections.contains(section)
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()

        tableview.register(UINib(nibName: "CustomizeSectionHeaderCell", bundle: nil), forCellReuseIdentifier: "CustomizeSectionHeaderCell")
        tableview.register(UINib(nibName: "CustomizePersonalInfoCell", bundle: nil), forCellReuseIdentifier: "CustomizePersonalInfoCell")
        tableview.register(UINib(nibName: "CustomizeTextInputCell", bundle: nil), forCellReuseIdentifier: "CustomizeTextInputCell")
        tableview.register(UINib(nibName: "CustomizeCheckEntryCell", bundle: nil), forCellReuseIdentifier: "CustomizeCheckEntryCell")
        tableview.register(UINib(nibName: "CustomizeChipsCell", bundle: nil), forCellReuseIdentifier: "CustomizeChipsCell")
        tableview.register(UINib(nibName: "CustomizeEntryEditCell", bundle: nil), forCellReuseIdentifier: "CustomizeEntryEditCell")
        tableview.delegate = self
        tableview.dataSource = self
        tableview.rowHeight = UITableView.automaticDimension
        tableview.estimatedRowHeight = 80
        tableview.sectionHeaderTopPadding = 0
        tableview.keyboardDismissMode = .onDrag
        tableview.tableHeaderView = TableHeaderView
        tableview.tableFooterView = TableFooterView

        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChangeFrame(_:)),
                                               name: UIResponder.keyboardWillChangeFrameNotification, object: nil)

        // Buttons stay disabled until the AI content is loaded
        setActionsEnabled(false)
        Generate_Content_Api()
    }

    private func setActionsEnabled(_ isEnabled: Bool) {
        RegenerateBtn.isEnabled = isEnabled
        ApplyBtn.isEnabled = isEnabled
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        BackView.applyBottomShadow()
        sizeToFit(TableHeaderView) { self.tableview.tableHeaderView = $0 }
        sizeToFit(TableFooterView) { self.tableview.tableFooterView = $0 }
    }

    /// Resizes a table header / footer view to fit its Auto Layout content.
    private func sizeToFit(_ view: UIView, reassign: (UIView) -> Void) {
        let width = tableview.bounds.width
        let height = view.systemLayoutSizeFitting(CGSize(width: width, height: 0),
                                                  withHorizontalFittingPriority: .required,
                                                  verticalFittingPriority: .fittingSizeLevel).height
        if view.frame.width != width || view.frame.height != height {
            view.frame = CGRect(x: 0, y: 0, width: width, height: height)
            reassign(view)
        }
    }

    private func setupUI() {
        BackBtn.setTitleFont(style: .medium, size: 18)

        IntroLbl.setFont(style: .regular, size: 15)
        IntroLbl.textColor = ResumeColor.accent

        BannerView.backgroundColor = ResumeColor.tint
        BannerView.layer.cornerRadius = 12
        BannerTitleLbl.setFont(style: .medium, size: 14)
        BannerTitleLbl.textColor = ResumeColor.accent
        BannerNoteLbl.setFont(style: .regular, size: 12)
        BannerNoteLbl.textColor = ResumeColor.muted2

        NoteView.backgroundColor = ResumeColor.panelBg
        NoteView.layer.cornerRadius = 12
        NoteTitleLbl.setFont(style: .semibold, size: 13)
        RegenIconView.backgroundColor = ResumeColor.tint
        RegenIconView.layer.cornerRadius = 8
        ApplyIconView.backgroundColor = ResumeColor.accent
        ApplyIconView.layer.cornerRadius = 8
        [RegenTitleLbl, ApplyTitleLbl].forEach {
            $0?.setFont(style: .semibold, size: 13)
            $0?.textColor = ResumeColor.accent
        }
        [RegenBodyLbl, ApplyBodyLbl].forEach {
            $0?.setFont(style: .regular, size: 12.5)
            $0?.textColor = ResumeColor.muted2
        }

        FooterLineView.backgroundColor = ResumeColor.line
        CancelBtn.configuration = footerButtonConfig(title: "Cancel", image: nil, foreground: .black,
                                                     background: .white, stroke: UIColor(red: 0.82, green: 0.82, blue: 0.84, alpha: 1), strokeWidth: 1)
        RegenerateBtn.configuration = footerButtonConfig(title: "Regenerate with AI", image: "sparkles", foreground: ResumeColor.accent,
                                                         background: .white, stroke: ResumeColor.accent, strokeWidth: 1.5)
        ApplyBtn.configuration = footerButtonConfig(title: "Apply Changes to Template", image: "rectangle.split.2x1", foreground: .white,
                                                    background: ResumeColor.accent, stroke: nil, strokeWidth: 0)
    }

    private func footerButtonConfig(title: String, image: String?, foreground: UIColor, background: UIColor, stroke: UIColor?, strokeWidth: CGFloat) -> UIButton.Configuration {
        var config = UIButton.Configuration.filled()
        var attr = AttributedString(title)
        attr.font = UIFont(name: "Poppins-Medium", size: 15) ?? .systemFont(ofSize: 15, weight: .medium)
        config.attributedTitle = attr
        if let image = image {
            config.image = UIImage(systemName: image, withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .medium))
            config.imagePadding = 8
        }
        config.baseForegroundColor = foreground
        config.baseBackgroundColor = background
        config.background.cornerRadius = 12
        config.background.strokeColor = stroke
        config.background.strokeWidth = strokeWidth
        config.cornerStyle = .fixed
        return config
    }

    // MARK: - Section structure

    private func buildSections() {
        sections = [.personal, .summary, .role]
        if !educations.isEmpty { sections.append(.education) }
        if !chipGroups.isEmpty { sections.append(.skills) }
        if !internships.isEmpty { sections.append(.internship) }
        if !certifications.isEmpty { sections.append(.certifications) }
        if !projectList.isEmpty { sections.append(.projects) }
    }

    private func bodyRowCount(_ section: Section) -> Int {
        switch section {
        case .personal, .summary, .role: return 1
        case .education: return educations.count
        case .skills: return chipGroups.count
        case .internship: return internships.count
        case .certifications: return certifications.count
        case .projects: return projectList.count
        }
    }

    private func subtitle(for section: Section) -> String? {
        switch section {
        case .personal:
            if expandedSections.contains(.personal) { return "Update your basic details" }
            return [context.name, context.phone].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
        case .education:
            return countText(total: educations.count, unselected: unselectedEducation.count)
        case .skills:
            let languages = chipItems(.languages).count
            return "\(chipItems(.skills).count) skills · \(chipItems(.interests).count) interests · \(languages) language\(languages == 1 ? "" : "s")"
        case .internship:
            return countText(total: internships.count, unselected: unselectedInternships.count)
        case .certifications:
            return countText(total: certifications.count, unselected: unselectedCertifications.count)
        case .projects:
            return countText(total: projectList.count, unselected: unselectedProjects.count)
        case .summary, .role:
            return nil
        }
    }

    private func countText(total: Int, unselected: Int) -> String {
        if unselected == 0 {
            return "\(total) \(total == 1 ? "entry" : "entries")"
        }
        return "\(total - unselected) of \(total) selected"
    }

    /// Grows / shrinks a row while the user types in a text view.
    private func refreshRowHeights() {
        UIView.performWithoutAnimation {
            tableview.performBatchUpdates(nil)
        }
    }

    private func reloadSection(_ section: Section, animated: Bool = false) {
        guard let index = sections.firstIndex(of: section) else { return }
        tableview.reloadSections(IndexSet(integer: index), with: animated ? .automatic : .none)
    }

    private static func toggle<T: Hashable>(_ value: T, in set: inout Set<T>) {
        if set.contains(value) {
            set.remove(value)
        } else {
            set.insert(value)
        }
    }

    // MARK: - Building the context

    /// Selected + edited content in the AI response shape, sent to resume/post-resume.
    private func contextForTemplate() -> ResumeContext {
        var c = ResumeContext()

        if isIncluded(.personal) {
            c.name = context.name
            c.email = context.email
            c.phone = context.phone
            c.address = context.address
            c.profileImage = includeProfilePhoto ? photoPath : nil
        }
        if isIncluded(.summary) { c.profile = context.profile }
        if isIncluded(.role) { c.role = context.role }

        c.education = isIncluded(.education) ? educations.enumerated().filter { !unselectedEducation.contains($0.offset) }.map { $0.element } : []
        c.internship = isIncluded(.internship) ? internships.enumerated().filter { !unselectedInternships.contains($0.offset) }.map { $0.element } : []
        c.certifications = isIncluded(.certifications) ? certifications.enumerated().filter { !unselectedCertifications.contains($0.offset) }.map { $0.element } : []
        c.projects = isIncluded(.projects) ? projectList.enumerated().filter { !unselectedProjects.contains($0.offset) }.map { $0.element } : []

        let skillsOn = isIncluded(.skills)
        func selected(_ group: ChipGroup) -> [String] {
            guard skillsOn else { return [] }
            let off = unselectedChips[group] ?? []
            return chipItems(group).filter { !off.contains($0) }
        }
        c.skills = selected(.skills)
        c.areainterest = selected(.interests)
        c.languages = selected(.languages)
        c.softSkill = selected(.softSkills)
        return c
    }

    /// Same selection in the post-resume / generate-content request shape (profile = photo URL, no AI fields).
    private func contextForRegenerate() -> ResumeContext {
        var c = contextForTemplate()
        c.profile = c.profileImage
        c.profileImage = nil
        c.role = nil
        c.internship = c.internship?.map { var item = $0; item.description = nil; return item }
        c.certifications = c.certifications?.map { var item = $0; item.description = nil; return item }
        c.projects = c.projects?.map { var item = $0; item.description = nil; return item }
        return c
    }

    /// Request for resume/post-resume and resume/post-edited-resume with the current template.
    private func resumeRequest(context: ResumeContext) -> ResumeRequest {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: Date())

        var request = ResumeRequest()
        request.context = context
        request.templateNumber = templateNumber
        request.themeColor = themeColor
        request.idMember = Int(memberId)
        request.bucket = "gradit-communication"
        request.bucketPath = "placement/\(collegeId)/\(dateString)"
        return request
    }

    // MARK: - API

    /// Loads the AI written content (summary, role, descriptions) for the resume being edited.
    func Generate_Content_Api() {
        var request = GenerateContentRequest()
        request.context = requestContext

        APiCallManager.shared.callApi(
            url: APIEndpoints.resume_generate_content,
            httpMethod: .post,
            isBaseUrl: false,
            queryParam: nil,
            requestBody: request
        ) { [weak self] (result: Result<GenerateContentResponse, Error>) in

            guard let self = self else { return }

            switch result {
            case .success(let success):
                if success.status == true, let aiContext = success.data?.context {
                    self.context = aiContext
                    self.includeProfilePhoto = self.photoPath != nil
                    self.buildSections()
                    self.tableview.reloadData()
                    self.setActionsEnabled(true)
                } else {
                    self.showLoadFailed(message: success.message)
                }
            case .failure(let failure):
                print(failure.localizedDescription)
                self.showLoadFailed(message: nil)
            }
        }
    }

    private func showLoadFailed(message: String?) {
        AlertHelper.showOKAlert(on: self, title: "Failed", message: message ?? "Unable to load the resume content. Please try again.", okTitle: "Ok") {
            self.dismiss(animated: true)
        }
    }

    /// Regenerate with AI: creates a new resume from the edited details and selections.
    func Regenerate_Resume_Api() {
        let regenerateContext = contextForRegenerate()
        postResume(url: APIEndpoints.resume_post_resume, context: regenerateContext, sourceContext: regenerateContext)
    }

    /// Apply Changes to Template: creates the resume with the edited content exactly as it is.
    func Post_Edited_Resume_Api() {
        postResume(url: APIEndpoints.resume_post_edited_resume, context: contextForTemplate(), sourceContext: contextForRegenerate())
    }

    /// - Parameters:
    ///   - context: content sent to the API.
    ///   - sourceContext: details passed back to the preview, used if the student taps Edit content again.
    private func postResume(url: String, context: ResumeContext, sourceContext: ResumeContext) {
        APiCallManager.shared.callApi(
            url: url,
            httpMethod: .post,
            isBaseUrl: false,
            queryParam: nil,
            requestBody: resumeRequest(context: context)
        ) { [weak self] (result: Result<ResumeUploadResponse, Error>) in

            guard let self = self else { return }

            switch result {
            case .success(let success):
                if success.status == true, let fileUrl = success.data?.first?.file_url, !fileUrl.isEmpty {
                    self.onResumeUpdated?(fileUrl, sourceContext)
                    self.dismiss(animated: true)
                } else {
                    AlertHelper.showOKAlert(on: self, title: "Failed", message: "Resume genaration is failed", okTitle: "Ok")
                }
            case .failure(let failure):
                print(failure.localizedDescription)
                AlertHelper.showOKAlert(on: self, title: "Failed", message: "Resume genaration is failed. Please try again.", okTitle: "Ok")
            }
        }
    }

    // MARK: - Actions

    @IBAction func BackAct(_ sender: Any) {
        dismiss(animated: true)
    }

    @IBAction func RegenerateAct(_ sender: Any) {
        view.endEditing(true)
        guard isNameValid() else { return }

        AlertHelper.showOKCancelAlert(on: self, title: "Regenerate with AI",
                                      message: "A new resume will be created by AI using your edited details. The AI may reword some of your content. Continue?",
                                      okTitle: "Regenerate", cancelTitle: "Cancel", okAction: {
            self.Regenerate_Resume_Api()
        })
    }

    @IBAction func ApplyAct(_ sender: Any) {
        view.endEditing(true)
        guard isNameValid() else { return }

        AlertHelper.showOKCancelAlert(on: self, title: "Confirm",
                                      message: "Are you sure want to apply these changes to your resume?",
                                      okTitle: "Ok", cancelTitle: "Cancel", okAction: {
            self.Post_Edited_Resume_Api()
        })
    }

    private func isNameValid() -> Bool {
        if isIncluded(.personal), (context.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            AlertHelper.showOKAlert(on: self, title: "Name required", message: "Please enter your full name in Personal Information.", okTitle: "Ok")
            return false
        }
        return true
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frame = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else { return }
        let keyboardFrame = view.convert(frame, from: nil)
        let overlap = max(0, tableview.frame.maxY - keyboardFrame.minY)
        tableview.contentInset.bottom = overlap
        tableview.verticalScrollIndicatorInsets.bottom = overlap
    }

    private func openDatePicker(index: Int, isFrom: Bool) {
        guard index < internships.count else { return }
        dateTarget = (index, isFrom)

        let picker = DatePickerVC()
        picker.modalPresentationStyle = .overCurrentContext
        picker.delegate = self
        picker.dateSelection = 2
        picker.date = isFrom ? internships[index].from : internships[index].to
        picker.view.backgroundColor = .black.withAlphaComponent(0.6)
        present(picker, animated: false)
    }
}

// MARK: - Table view

extension CustomizeResumeVC: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let item = sections[section]
        return 1 + (expandedSections.contains(item) ? bodyRowCount(item) : 0)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let section = sections[indexPath.section]

        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeSectionHeaderCell", for: indexPath) as! CustomizeSectionHeaderCell
            cell.configure(title: section.title, icon: section.icon, subtitle: subtitle(for: section), isAI: section.isAI,
                           isIncluded: isIncluded(section), isExpanded: expandedSections.contains(section))
            cell.onIncludeTapped = { [weak self] in
                guard let self = self else { return }
                Self.toggle(section, in: &self.hiddenSections)
                if let index = self.sections.firstIndex(of: section) {
                    tableView.reloadRows(at: [IndexPath(row: 0, section: index)], with: .none)
                }
            }
            return cell
        }

        let row = indexPath.row - 1
        let isFirst = row == 0
        let isLast = row == bodyRowCount(section) - 1

        switch section {
        case .personal:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizePersonalInfoCell", for: indexPath) as! CustomizePersonalInfoCell
            cell.configure(name: context.name, email: context.email, phone: context.phone, address: context.address,
                           photoPath: photoPath, includePhoto: includeProfilePhoto)
            cell.onPhotoToggled = { [weak self] isOn in
                self?.includeProfilePhoto = isOn
            }
            cell.onFieldChanged = { [weak self] field, text in
                switch field {
                case .name: self?.context.name = text
                case .email: self?.context.email = text
                case .phone: self?.context.phone = text
                case .address: self?.context.address = text
                }
            }
            cell.onHeightChange = { [weak self] in self?.refreshRowHeights() }
            return cell

        case .summary, .role:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeTextInputCell", for: indexPath) as! CustomizeTextInputCell
            if section == .summary {
                cell.configure(title: "Summary", text: context.profile, isMultiline: true, help: nil)
                cell.onTextChanged = { [weak self] text in self?.context.profile = text }
            } else {
                cell.configure(title: "Career role", text: context.role, isMultiline: false, help: "Shown under your name at the top of the resume.")
                cell.onTextChanged = { [weak self] text in self?.context.role = text }
            }
            cell.onHeightChange = { [weak self] in self?.refreshRowHeights() }
            return cell

        case .education:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeCheckEntryCell", for: indexPath) as! CustomizeCheckEntryCell
            let item = educations[row]
            let percentage = (item.percentage ?? "").isEmpty ? nil : "\(item.percentage ?? "")%"
            let sub = [item.institution, percentage].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
            cell.configure(title: item.classDegree, subtitle: sub, isSelected: !unselectedEducation.contains(row), isFirst: isFirst, isLast: isLast)
            return cell

        case .skills:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeChipsCell", for: indexPath) as! CustomizeChipsCell
            let group = chipGroups[row]
            let items = chipItems(group)
            let off = unselectedChips[group] ?? []
            cell.configure(title: group.title, items: items, selectedItems: Set(items.filter { !off.contains($0) }),
                           tableWidth: tableView.bounds.width, isFirst: isFirst, isLast: isLast)
            cell.onToggle = { [weak self] value in
                guard let self = self else { return }
                var set = self.unselectedChips[group] ?? []
                Self.toggle(value, in: &set)
                self.unselectedChips[group] = set
                tableView.reloadRows(at: [indexPath], with: .none)
            }
            return cell

        case .internship:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeEntryEditCell", for: indexPath) as! CustomizeEntryEditCell
            let item = internships[row]
            cell.configure(kind: .internship, title: item.designation, subtitle: nil, company: item.companyName,
                           from: item.from, to: item.to, description: item.description,
                           isSelected: !unselectedInternships.contains(row), isFirst: isFirst, isLast: isLast)
            cell.onToggle = { [weak self] in
                guard let self = self else { return }
                Self.toggle(row, in: &self.unselectedInternships)
                self.reloadSection(.internship)
            }
            cell.onFieldChanged = { [weak self] field, text in
                switch field {
                case .designation: self?.context.internship?[row].designation = text
                case .company: self?.context.internship?[row].companyName = text
                case .description: self?.context.internship?[row].description = text
                default: break
                }
            }
            cell.onDateTapped = { [weak self] isFrom in self?.openDatePicker(index: row, isFrom: isFrom) }
            cell.onHeightChange = { [weak self] in self?.refreshRowHeights() }
            return cell

        case .certifications:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeEntryEditCell", for: indexPath) as! CustomizeEntryEditCell
            let item = certifications[row]
            let sub = [item.institute, item.duration].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
            cell.configure(kind: .certification, title: item.courseName, subtitle: sub, description: item.description,
                           isSelected: !unselectedCertifications.contains(row), isFirst: isFirst, isLast: isLast)
            cell.onToggle = { [weak self] in
                guard let self = self else { return }
                Self.toggle(row, in: &self.unselectedCertifications)
                self.reloadSection(.certifications)
            }
            cell.onFieldChanged = { [weak self] field, text in
                switch field {
                case .title: self?.context.certifications?[row].courseName = text
                case .description: self?.context.certifications?[row].description = text
                default: break
                }
            }
            cell.onHeightChange = { [weak self] in self?.refreshRowHeights() }
            return cell

        case .projects:
            let cell = tableView.dequeueReusableCell(withIdentifier: "CustomizeEntryEditCell", for: indexPath) as! CustomizeEntryEditCell
            let item = projectList[row]
            cell.configure(kind: .project, title: item.title, subtitle: nil, description: item.description,
                           isSelected: !unselectedProjects.contains(row), isFirst: isFirst, isLast: isLast)
            cell.onToggle = { [weak self] in
                guard let self = self else { return }
                Self.toggle(row, in: &self.unselectedProjects)
                self.reloadSection(.projects)
            }
            cell.onFieldChanged = { [weak self] field, text in
                switch field {
                case .title: self?.context.projects?[row].title = text
                case .description: self?.context.projects?[row].description = text
                default: break
                }
            }
            cell.onHeightChange = { [weak self] in self?.refreshRowHeights() }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let section = sections[indexPath.section]

        if indexPath.row == 0 {
            view.endEditing(true)
            Self.toggle(section, in: &expandedSections)
            reloadSection(section, animated: true)
        } else if section == .education {
            Self.toggle(indexPath.row - 1, in: &unselectedEducation)
            reloadSection(.education)
        }
    }

    // Plain spacing between the section cards
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return .leastNormalMagnitude
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return nil
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 10
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView()
    }
}

// MARK: - Date picker (internship From / To)

extension CustomizeResumeVC: Datepicker {

    func date(date: String) {
        guard let target = dateTarget, target.index < internships.count else { return }
        if target.isFrom {
            context.internship?[target.index].from = date
        } else {
            context.internship?[target.index].to = date
        }
        dateTarget = nil
        if let section = sections.firstIndex(of: .internship) {
            tableview.reloadRows(at: [IndexPath(row: target.index + 1, section: section)], with: .none)
        }
    }
}
