//
//  NewEventCreationViewController.swift
//  Vs_GradItCollege
//
//  Step 1 of the event creation flow: title, description, venue, date and schedule.
//  Header + advertisement follow PlusNewTextViewControllerViewController; the form follows the "New Event" design.
//

import UIKit

@available(iOS 16.0, *)
class NewEventCreationViewController: UIViewController {

    // MARK: - Header & advertisement
    @IBOutlet weak var customTabBar: CustomTabBar!
    @IBOutlet weak var bigImg: UIImageView!
    @IBOutlet weak var smallImg: UIImageView!

    // MARK: - Sub navigation
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var navTitleLabel: UILabel!

    // MARK: - Form
    @IBOutlet weak var formScrollView: UIScrollView!

    @IBOutlet weak var titleCardView: UIViewX!
    @IBOutlet weak var titleHeaderLabel: UILabel!
    @IBOutlet weak var titleFieldView: UIViewX!
    @IBOutlet weak var titleTextField: UITextField!

    @IBOutlet weak var descriptionCardView: UIViewX!
    @IBOutlet weak var descriptionHeaderLabel: UILabel!
    @IBOutlet weak var charCountBadgeView: UIViewX!
    @IBOutlet weak var charCountLabel: UILabel!
    @IBOutlet weak var descriptionFieldView: UIViewX!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var descriptionPlaceholderLabel: UILabel!

    @IBOutlet weak var venueCardView: UIViewX!
    @IBOutlet weak var venueHeaderLabel: UILabel!
    @IBOutlet weak var venueFieldView: UIViewX!
    @IBOutlet weak var venuePinImageView: UIImageView!
    @IBOutlet weak var venueValueLabel: UILabel!
    @IBOutlet weak var venueHeaderPillView: UIViewX!
    @IBOutlet weak var venueChevronButton: UIButton!
    @IBOutlet weak var venueQuickFlowView: EventChipFlowView!
    @IBOutlet weak var venueDropdownView: UIViewX!
    @IBOutlet weak var venueTableView: UITableView!
    @IBOutlet weak var venueDropdownHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var venueEmptyStateView: EventDashedBorderView!
    @IBOutlet weak var venueEmptyIconImageView: UIImageView!
    @IBOutlet weak var venueRefreshButton: UIButton!

    @IBOutlet weak var eventDateHeaderLabel: UILabel!
    @IBOutlet weak var eventDateFieldView: UIViewX!
    @IBOutlet weak var eventDateLabel: UILabel!
    @IBOutlet weak var eventDateIconImageView: UIImageView!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var fromTimeFieldView: UIViewX!
    @IBOutlet weak var fromTimeLabel: UILabel!
    @IBOutlet weak var fromTimeIconImageView: UIImageView!
    @IBOutlet weak var toTimeFieldView: UIViewX!
    @IBOutlet weak var toTimeLabel: UILabel!
    @IBOutlet weak var toTimeIconImageView: UIImageView!
    @IBOutlet weak var presetsFlowView: EventChipFlowView!


    // MARK: - Footer
    @IBOutlet weak var footerView: UIView!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var submitButton: UIButton!

    // MARK: - Side menu (opened from the CustomTabBar profile icon)
    @IBOutlet weak var sideMenuView: UIView!
    @IBOutlet weak var changeRolesView: UIView!
    @IBOutlet weak var faqView: UIView!
    @IBOutlet weak var helpView: UIView!
    @IBOutlet weak var privacyPolicyView: UIView!
    @IBOutlet weak var termsAndConditionView: UIView!
    @IBOutlet weak var changePasswordView: UIView!
    @IBOutlet weak var logoutView: UIView!

    // MARK: - Inputs (same contract as PlusNewTextViewControllerViewController)
    var menuId: String!
    var backGroundImageUrl: String!
    var smallImageUrl: String!
    var addWebUrl: String!
    var str: [String] = []
    var strName: [String] = []
    var is_read_enabled = ""
    var is_write_enabled = ""
    var college_id = ""
    var member_id = ""
    var department_id = ""
    var venueList: [VenueData] = []

    // MARK: - Edit mode (opened from the Request List "Edit request" action)
    /// When set, the form is pre-filled from this request and submitting calls UpdateVenueRequest
    /// instead of moving on to recipient selection.
    var editingRequest: VenueRequest?
    /// Called after UpdateVenueRequest succeeds, so the Request List can reload.
    var onRequestUpdated: (() -> Void)?

    // MARK: - Edit mode (opened from the event details "Edit" button)
    /// When set, the form is pre-filled from this event and submitting calls ManageEvents with
    /// processtype "edit" (same contract as PlusNewTextViewControllerViewController) instead of
    /// moving on to recipient selection.
    var editingEvent: SenderPastEventsdatadetails?

    private var isEditMode: Bool { editingRequest != nil || editingEvent != nil }
    /// A published event keeps its venue, date and time; only the title and description can change.
    private var isScheduleLocked: Bool { editingEvent != nil }

    // MARK: - State
    private let descriptionMaxLength = 500
    private let descriptionWarningLength = 450
    private let singleLineMaxLength = 100
    private let venueRowHeight: CGFloat = 34
    private let venueDropdownChrome: CGFloat = 36   // header (28) + top/bottom padding (4 + 4)
    private let venueDropdownMaxHeight: CGFloat = 224

    /// Number of venues offered as Quick chips (the rest are only in the dropdown).
    private let venueQuickChipLimit = 3
    /// (title, start minutes, end minutes) — minutes measured from midnight.
    private let timePresets: [(title: String, from: Int, to: Int)] = [
        ("Morning (9-10 AM)", 9 * 60, 10 * 60),
        ("Midday (11:30-1)", 11 * 60 + 30, 13 * 60),
        ("Afternoon (2-4 PM)", 14 * 60, 16 * 60)
    ]

    /// Dropdown rows and Quick chips, built from `venueList` (GetVenueList API).
    private var venueOptions: [EventVenueOption] = []
    private var selectedVenue: EventVenueOption?
    private var isVenueDropdownOpen = false

    /// Nothing is pre-selected: the user must pick the date, then the start and end times.
    private var eventDate: Date?
    private var fromMinutes: Int?
    private var toMinutes: Int?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = .priorityColor
        
        college_id = UserDefaults.standard.string(forKey: DefaultsKeys.collegeid) ?? ""
        member_id = UserDefaults.standard.string(forKey: DefaultsKeys.memberid) ?? ""
        department_id = UserDefaults.standard.string(forKey: DefaultsKeys.deptid) ?? ""

        customTabBar.delegate = self
        sideMenuView.isHidden = true

        setupAdvertisement()
        setupSubNavigation()
        setupStackSpacing()
        setupFieldTitles()
        setupTextInputs()
        reloadTimePresets()
        setupVenueDropdown()
        setupScheduleFields()
        setupFooter()
        setupSideMenuGestures()
        setupDismissGesture()
        applyEditingRequest()

        updateCharacterCount()
        updateDateLabel()
        updateTimeLabels()

        if isScheduleLocked {
            applyScheduleLock()
        } else {
            getVenueList()
        }

        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChangeFrame(_:)),
                                               name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)),
                                               name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Soft upward shadow above the footer.
        footerView.layer.shadowPath = UIBezierPath(rect: footerView.bounds).cgPath
    }

    // MARK: - Setup

    private func setupAdvertisement() {
        bigImg.setAdImage(imageURL: backGroundImageUrl, adURL: addWebUrl, from: self)
        smallImg.setAdImage(imageURL: smallImageUrl,
                            adURL: addWebUrl,
                            placeholder: UIImage(named: "Default_Ad_small"),
                            from: self)
    }

    private func setupSubNavigation() {
        let arrowConfig = UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)
        backButton.setImage(UIImage(systemName: "arrow.left", withConfiguration: arrowConfig), for: .normal)
        backButton.tintColor = EventFormPalette.slate300
    }

    /// Slightly larger gaps above the chip rows, matching the design's spacing.
    private func setupStackSpacing() {
        (venueFieldView.superview as? UIStackView)?.setCustomSpacing(10, after: venueFieldView)
        if let timeColumns = fromTimeFieldView.superview?.superview as? UIStackView {
            (timeColumns.superview as? UIStackView)?.setCustomSpacing(10, after: timeColumns)
        }
    }

    private func setupFieldTitles() {
        titleHeaderLabel.setEventFieldTitle("Title", isRequired: true)
        descriptionHeaderLabel.setEventFieldTitle("Description", isRequired: true)
        venueHeaderLabel.setEventFieldTitle("Venue / Location", isRequired: true)
        eventDateHeaderLabel.setEventFieldTitle("Event Date", isRequired: true)
    }

    private func setupTextInputs() {
        let placeholderAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: EventFormPalette.slate400,
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ]
        titleTextField.attributedPlaceholder = NSAttributedString(
            string: "Enter event title (e.g. Annual Sports Meet)", attributes: placeholderAttributes)
        titleTextField.delegate = self
        titleTextField.returnKeyType = .done

        descriptionTextView.delegate = self
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        descriptionTextView.textContainer.lineFragmentPadding = 4

        venuePinImageView.image = .venueLocationIcon
        venuePinImageView.tintColor = EventFormPalette.slate400

        let chevronConfig = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
        venueChevronButton.setImage(UIImage(systemName: "chevron.down", withConfiguration: chevronConfig), for: .normal)
        venueChevronButton.tintColor = EventFormPalette.slate400
    }

    /// Shows only the presets that are still available for the selected date
    /// (on today's date, presets whose start time has passed are hidden).
    private func reloadTimePresets() {
        let presetChips = timePresets.enumerated()
            .filter { !isEventToday || $0.element.from >= earliestStartMinutes }
            .map { index, preset -> EventChipButton in
                let chip = EventChipButton(title: preset.title, style: .preset)
                chip.tag = index
                chip.addTarget(self, action: #selector(timePresetTapped(_:)), for: .touchUpInside)
                return chip
            }
        presetsFlowView.setItems(presetChips, leadingCaption: presetChips.isEmpty ? nil : "Presets:")
        presetsFlowView.isHidden = presetChips.isEmpty
    }

    private func setupVenueDropdown() {
        venueTableView.register(UINib(nibName: EventVenueOptionTableViewCell.identifier, bundle: nil),
                                forCellReuseIdentifier: EventVenueOptionTableViewCell.identifier)
        venueTableView.dataSource = self
        venueTableView.delegate = self
        venueTableView.rowHeight = venueRowHeight
        venueTableView.separatorInset = .zero
        venueTableView.separatorColor = EventFormPalette.slate100
        venueTableView.tableFooterView = UIView()
        venueDropdownView.isHidden = true

        // Empty state ("no venue for your department")
        venueEmptyIconImageView.image = UIImage(systemName: "location.slash",
                                                withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold))
        venueEmptyIconImageView.tintColor = EventFormPalette.amber800

        var refreshConfig = UIButton.Configuration.plain()
        refreshConfig.background.backgroundColor = .white
        refreshConfig.background.strokeColor = EventFormPalette.amber300
        refreshConfig.background.strokeWidth = 1.5
        refreshConfig.background.cornerRadius = 10
        refreshConfig.cornerStyle = .fixed
        refreshConfig.baseForegroundColor = EventFormPalette.amber800
        refreshConfig.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
        refreshConfig.image = UIImage(systemName: "arrow.triangle.2.circlepath",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .bold))
        refreshConfig.imagePadding = 6
        var refreshTitle = AttributedString("Refresh")
        refreshTitle.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        refreshConfig.attributedTitle = refreshTitle
        venueRefreshButton.setTitle(nil, for: .normal)
        venueRefreshButton.configuration = refreshConfig
        venueEmptyStateView.isHidden = true

        updateVenueValue()
    }

    private func setupScheduleFields() {
        let calendarConfig = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        eventDateIconImageView.image = UIImage(systemName: "calendar", withConfiguration: calendarConfig)
        eventDateIconImageView.tintColor = EventFormPalette.slate500

        let clockConfig = UIImage.SymbolConfiguration(pointSize: 12, weight: .medium)
        [fromTimeIconImageView, toTimeIconImageView].forEach {
            $0?.image = UIImage(systemName: "clock", withConfiguration: clockConfig)
            $0?.tintColor = EventFormPalette.slate500
        }
    }

    private func setupFooter() {
        footerView.layer.shadowColor = UIColor.black.cgColor
        footerView.layer.shadowOpacity = 0.04
        footerView.layer.shadowRadius = 8
        footerView.layer.shadowOffset = CGSize(width: 0, height: -4)

        var cancelConfig = UIButton.Configuration.plain()
        cancelConfig.background.backgroundColor = EventFormPalette.slate100
        cancelConfig.background.strokeColor = EventFormPalette.slate300
        cancelConfig.background.strokeWidth = 1
        cancelConfig.background.cornerRadius = 12
        cancelConfig.cornerStyle = .fixed
        cancelConfig.baseForegroundColor = EventFormPalette.slate700
        cancelConfig.attributedTitle = footerTitle("Cancel")
        // Titles set in the XIB override configuration titles, so clear them first.
        cancelButton.setTitle(nil, for: .normal)
        cancelButton.configuration = cancelConfig

        var submitConfig = UIButton.Configuration.plain()
        submitConfig.baseForegroundColor = .white
        let submitTitle = editingEvent != nil ? "Update Event" : (editingRequest != nil ? "Update Request" : "Check Venue Availability")
        submitConfig.attributedTitle = footerTitle(submitTitle)
        submitConfig.image = UIImage(systemName: isEditMode ? "checkmark" : "chevron.forward",
                                     withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        submitConfig.imagePlacement = .trailing
        submitConfig.imagePadding = 8
        submitButton.setTitle(nil, for: .normal)
        submitButton.configuration = submitConfig
    }

    private func footerTitle(_ text: String) -> AttributedString {
        var title = AttributedString(text)
        title.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        return title
    }

    private func setupSideMenuGestures() {
        changeRolesView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(priorityVc)))
        faqView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(faqRedirect)))
        helpView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(helpRedirect)))
        privacyPolicyView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(privacyPolicyRedirect)))
        termsAndConditionView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(termsAndCondition)))
        changePasswordView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(changePassowrdVC)))
        logoutView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(logoutPressed)))
    }

    /// Tapping anywhere outside an input closes the venue dropdown and the keyboard.
    private func setupDismissGesture() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        tap.cancelsTouchesInView = false
        tap.delegate = self
        formScrollView.addGestureRecognizer(tap)
    }
    
    /// Pre-fills the form from `editingRequest` or `editingEvent` (title, description, venue, date and time).
    private func applyEditingRequest() {
        if let request = editingRequest {
            navTitleLabel.text = "Edit Request"
            prefill(title: request.title,
                    description: request.description,
                    venueId: request.venueid,
                    venueName: request.venuename,
                    date: request.eventdate,
                    startTime: request.starttime,
                    endTime: request.endtime)
        } else if let event = editingEvent {
            navTitleLabel.text = "Edit Event"
            prefill(title: event.topic,
                    description: event.body,
                    venueId: event.venueid,
                    venueName: event.venue,
                    date: event.event_date,
                    // Older events only have a single `event_time`.
                    startTime: event.starttime ?? event.event_time,
                    endTime: event.endtime)
        }
    }

    private func prefill(title: String?, description: String?, venueId: Int?, venueName: String?,
                         date: String?, startTime: String?, endTime: String?) {
        titleTextField.text = title
        descriptionTextView.text = String((description ?? "").prefix(descriptionMaxLength))

        if let venueId = venueId {
            let name = (venueName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            // Replaced by the matching GetVenueList entry once the venue list loads.
            selectedVenue = EventVenueOption(id: venueId, shortName: name, displayName: name)
        }

        eventDate = parseRequestDate(date).map { Calendar.current.startOfDay(for: $0) }
        if eventDate != nil {
            fromMinutes = parseRequestTime(startTime)
            toMinutes = parseRequestTime(endTime)
        }
        reloadTimePresets()
    }

    /// Shows the event's venue, date and time as read-only values (editing a published event).
    private func applyScheduleLock() {
        guard let event = editingEvent else { return }

        // Venue: the event's own venue name; no dropdown, quick chips or refresh.
        venueValueLabel.text = event.venue.flatMap { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0 }
            ?? selectedVenue?.displayName ?? "-"
        venueValueLabel.textColor = EventFormPalette.slate700
        venueFieldView.isHidden = false
        venueQuickFlowView.isHidden = true
        venueHeaderPillView.isHidden = true
        venueEmptyStateView.isHidden = true
        venueChevronButton.isHidden = true

        // Date and time: keep the original text when it can't be parsed.
        if eventDate == nil, let rawDate = event.event_date, !rawDate.isEmpty {
            eventDateLabel.text = rawDate
            eventDateLabel.textColor = EventFormPalette.slate700
        }
        if fromMinutes == nil, let rawStart = event.starttime ?? event.event_time, !rawStart.isEmpty {
            fromTimeLabel.text = rawStart
            fromTimeLabel.textColor = EventFormPalette.slate700
        }
        if toMinutes == nil {
            toTimeLabel.text = event.endtime ?? "-"
            toTimeLabel.textColor = EventFormPalette.slate700
        }
        presetsFlowView.isHidden = true

        // Greyed out and not tappable.
        for field in [venueFieldView, eventDateFieldView, fromTimeFieldView, toTimeFieldView] {
            field?.isUserInteractionEnabled = false
            field?.backgroundColor = EventFormPalette.slate100
        }
    }

    /// GetVenueRequestList sends `eventdate` as dd/MM/yyyy.
    private func parseRequestDate(_ value: String?) -> Date? {
        parse(value, formats: ["dd/MM/yyyy", "dd-MM-yyyy", "yyyy-MM-dd"])
    }

    /// GetVenueRequestList sends 24-hour times ("09:00"); 12-hour values are accepted too.
    private func parseRequestTime(_ value: String?) -> Int? {
        parse(value, formats: ["HH:mm", "H:mm", "HH:mm:ss", "hh:mm a", "h:mm a"]).map { minutesFromMidnight(of: $0) }
    }

    private func parse(_ value: String?, formats: [String]) -> Date? {
        guard let text = value?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        for format in formats {
            formatter.dateFormat = format
            if let date = formatter.date(from: text) { return date }
        }
        return nil
    }

    //MARK: Api Calls
    
    func getVenueList() {
        
        let venueListRequest = EventVenueListModel(
            collegeid: college_id,
            userid: member_id,
            departmentid: department_id
        )
       
        APiCallManager.shared.callApi(
            url: APIEndpoints.GetVenueList,
            httpMethod: .post,
            queryParam: nil,
            requestBody: venueListRequest
        ) { [weak self] (result: Result<VenueResponse, Error>) in
            
            guard let self = self else { return }
            
            switch result {
                
            case .success(let success):
                
                self.venueList = success.data ?? []
                self.applyVenueList()
                
            case .failure(let error):
                print(error.localizedDescription)
                self.venueList = []
                self.applyVenueList()
            }
        }
    }

    /// Checks whether the selected venue is free for the chosen date and time slot.
    /// Calls `completion` with the availability details, or nil if the request itself failed.
    func checkVenueAvailability(venueId: Int,
                                date: Date,
                                startTime: Date,
                                endTime: Date,
                                completion: @escaping (VenueAvailabilityResponse?) -> Void) {
        
        let availabilityRequest = VenueAvailabilityModel(
            collegeid: college_id,
            venueid: String(venueId),
            eventdate: apiString(from: date, format: "dd-MM-yyyy"),
            starttime: apiString(from: startTime, format: "hh:mm a"),
            endtime: apiString(from: endTime, format: "hh:mm a")
        )
        
        APiCallManager.shared.callApi(
            url: APIEndpoints.CheckVenueAvailability,
            httpMethod: .post,
            queryParam: nil,
            requestBody: availabilityRequest
        ) { (result: Result<VenueAvailabilityResponse, Error>) in
            
            switch result {
                
            case .success(let response):
                completion(response)
                
            case .failure(let error):
                print(error.localizedDescription)
                completion(nil)
            }
        }
    }

    /// Saves the edited request. On success, informs the user, dismisses and lets the Request List reload.
    func updateVenueRequest(_ request: VenueRequest,
                            title: String,
                            description: String,
                            venueId: Int,
                            date: Date,
                            startTime: Date,
                            endTime: Date) {
        guard let bookingId = request.bookingid else {
            showAlert("Unable to update this request. Please try again.")
            return
        }

        let updateRequest = UpdateVenueRequestModel(
            collegeid: college_id,
            userid: member_id,
            bookingid: String(bookingId),
            venueid: String(venueId),
            title: title,
            description: description,
            eventdate: apiString(from: date, format: "dd/MM/yyyy"),
            starttime: apiString(from: startTime, format: "h:mm a"),
            endtime: apiString(from: endTime, format: "h:mm a")
        )

        submitButton.isEnabled = false
        APiCallManager.shared.callApi(
            url: APIEndpoints.UpdateVenueRequest,
            httpMethod: .post,
            queryParam: nil,
            requestBody: updateRequest
        ) { [weak self] (result: Result<VenueRequestActionResponse, Error>) in

            guard let self = self else { return }
            self.submitButton.isEnabled = true

            switch result {

            case .success(let response):
                guard response.Status == 1 else {
                    self.showAlert(response.Message ?? "Unable to update this request. Please try again.")
                    return
                }
                let alert = UIAlertController(title: "",
                                              message: response.Message ?? "Request updated.",
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    let onRequestUpdated = self.onRequestUpdated
                    self.dismiss(animated: true) {
                        onRequestUpdated?()
                    }
                })
                self.present(alert, animated: true)

            case .failure(let error):
                print(error.localizedDescription)
                self.showAlert("Unable to update this request. Please check your connection and try again.")
            }
        }
    }

    /// "Are You Sure Want To Submit?" confirmation, as in PlusNewTextViewControllerViewController.
    private func confirmEventUpdate(_ event: SenderPastEventsdatadetails, title: String, description: String) {
        let alert = UIAlertController(title: "", message: "Are You Sure Want To Submit?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.updateEvent(event, title: title, description: description)
        })
        present(alert, animated: true)
    }

    /// Edits a published event with ManageEvents (processtype "edit"). Only the title and description change;
    /// venue, date and time are sent back unchanged, in the same formats as the "add" call
    /// (dd/MM/yyyy and hh:mm a), or as received when they can't be parsed.
    func updateEvent(_ event: SenderPastEventsdatadetails, title: String, description: String) {
        let originalDate = parseRequestDate(event.event_date)
        let startText = event.starttime ?? event.event_time
        let day = originalDate.map { Calendar.current.startOfDay(for: $0) } ?? Calendar.current.startOfDay(for: Date())
        func apiTime(_ value: String?) -> String? {
            guard let minutes = parseRequestTime(value),
                  let time = Calendar.current.date(byAdding: .minute, value: minutes, to: day) else { return value }
            return apiString(from: time, format: "hh:mm a")
        }

        var particular = EventParticualrModal()

        particular.eventid = event.eventid
        particular.eventbody = description
        particular.eventdate = originalDate.map { apiString(from: $0, format: "dd/MM/yyyy") } ?? event.event_date
        particular.eventvenue = event.venue
        particular.venueid = event.venueid.map { String($0) }
        particular.starttime = apiTime(startText)
        particular.endtime = apiTime(event.endtime)
        particular.eventtopic = title

        particular.processtype = "edit"
        particular.collegeid = college_id
        particular.staffid = member_id
        particular.Callertype = UserDefaults.standard.string(forKey: DefaultsKeys.priority)
        particular.receivertype = ""

        particular.isparent = false
        particular.isstaff = false
        particular.isstudent = false
        particular.receiveridlist = ""

        submitButton.isEnabled = false
        APiCallManager.shared.callApi(
            url: APIEndpoints.ManageEvents,
            httpMethod: .post,
            queryParam: nil,
            requestBody: particular
        ) { [weak self] (result: Result<EventParticularResponce, Error>) in

            guard let self = self else { return }
            self.submitButton.isEnabled = true

            switch result {

            case .success(let response):
                guard response.Status == 1 else {
                    self.showAlert(response.Message ?? "Unable to update this event. Please try again.")
                    return
                }
                let alert = UIAlertController(title: "", message: response.Message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                    // Same as PlusNewTextViewControllerViewController: back to the home screen so every list reloads.
                    let vc = NewHomescreenVC()
                    vc.modalPresentationStyle = .fullScreen
                    self.present(vc, animated: true)
                })
                self.present(alert, animated: true)

            case .failure(let error):
                print(error.localizedDescription)
                self.showAlert("Unable to update this event. Please check your connection and try again.")
            }
        }
    }

    /// Fixed-locale formatting for API values, so "AM"/"PM" and digits don't follow the device language.
    private func apiString(from date: Date, format: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter.string(from: date)
    }

    // MARK: - Display helpers

    private func updateCharacterCount() {
        let count = descriptionTextView.text.count
        let isNearLimit = count >= descriptionWarningLength
        charCountLabel.text = "\(count)/\(descriptionMaxLength)"
        charCountLabel.textColor = isNearLimit ? EventFormPalette.amber600 : EventFormPalette.slate600
        charCountBadgeView.backgroundColor = isNearLimit ? EventFormPalette.amber50 : EventFormPalette.slate100
        descriptionPlaceholderLabel.isHidden = !descriptionTextView.text.isEmpty
    }

    private var isEventToday: Bool {
        eventDate.map { Calendar.current.isDateInToday($0) } ?? false
    }

    /// First selectable start minute for today (the next whole minute after now).
    private var earliestStartMinutes: Int {
        minutesFromMidnight(of: Date()) + 1
    }

    /// When the date changes to today, clear any chosen time that has already passed
    /// so the user picks a valid one (times are never auto-selected).
    private func clearPastTimesForSelectedDate() {
        guard isEventToday else { return }
        if let from = fromMinutes, from < earliestStartMinutes { fromMinutes = nil }
        if let to = toMinutes, to < earliestStartMinutes { toMinutes = nil }
    }

    private func updateDateLabel() {
        setValue(eventDate?.dateString("dd/MM/yyyy"), placeholder: "Select date", on: eventDateLabel)
    }

    private func updateTimeLabels() {
        setValue(fromMinutes.map { timeDate(for: $0).dateString("hh:mm a") }, placeholder: "Start time", on: fromTimeLabel)
        setValue(toMinutes.map { timeDate(for: $0).dateString("hh:mm a") }, placeholder: "End time", on: toTimeLabel)
        updateDuration()
    }

    /// Shows the value in dark text, or the placeholder in grey when nothing is selected.
    private func setValue(_ value: String?, placeholder: String, on label: UILabel) {
        label.text = value ?? placeholder
        label.textColor = value == nil ? EventFormPalette.slate400 : EventFormPalette.slate800
    }

    private func updateDuration() {
        let caption = NSMutableAttributedString(string: "Duration: ", attributes: [
            .font: UIFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: EventFormPalette.slate600
        ])

        let value: String
        let color: UIColor
        if let from = fromMinutes, let to = toMinutes {
            let difference = to - from
            if difference < 0 {
                value = "Invalid range"
                color = EventFormPalette.rose600
            } else {
                let hours = difference / 60
                let minutes = difference % 60
                var parts: [String] = []
                if hours > 0 { parts.append("\(hours)h") }
                if minutes > 0 || hours == 0 { parts.append("\(minutes)m") }
                value = parts.joined(separator: " ")
                color = EventFormPalette.purple700
            }
        } else {
            value = "--"
            color = EventFormPalette.slate400
        }
        caption.append(NSAttributedString(string: value, attributes: [
            .font: UIFont.systemFont(ofSize: 11, weight: .bold),
            .foregroundColor: color
        ]))
        durationLabel.attributedText = caption
    }

    /// Converts minutes-from-midnight into a Date on the selected event day (today if none is selected yet).
    private func timeDate(for minutes: Int) -> Date {
        let day = eventDate ?? Calendar.current.startOfDay(for: Date())
        return Calendar.current.date(byAdding: .minute, value: minutes, to: day) ?? day
    }

    /// Times depend on the date (past times are blocked for today), so the date is picked first.
    private func ensureDateSelected() -> Bool {
        guard eventDate != nil else {
            showAlert("Please select the event date first.")
            return false
        }
        return true
    }

    private func minutesFromMidnight(of date: Date) -> Int {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    /// Purple border + white fill while an input is focused, as in the design.
    private func setFocused(_ focused: Bool, field: UIViewX, card: UIViewX? = nil) {
        field.borderColor = focused ? EventFormPalette.purple600 : EventFormPalette.slate200
        field.backgroundColor = focused ? .white : EventFormPalette.slate50
        card?.borderColor = focused ? EventFormPalette.purple600 : EventFormPalette.slate200
    }

    // MARK: - Venue dropdown

    private func setVenueDropdown(open requestedOpen: Bool) {
        let open = requestedOpen && !venueOptions.isEmpty
        let wasOpen = isVenueDropdownOpen
        isVenueDropdownOpen = open
        if open {
            venueTableView.reloadData()
            let rowsHeight = CGFloat(venueOptions.count) * venueRowHeight
            venueDropdownHeightConstraint.constant = min(venueDropdownMaxHeight, venueDropdownChrome + rowsHeight)
        }
        venueDropdownView.isHidden = !open
        setFocused(open, field: venueFieldView)
        UIView.animate(withDuration: 0.2) {
            self.venueChevronButton.transform = open ? CGAffineTransform(rotationAngle: .pi) : .identity
        }
        // Bring the list on screen when it opens near the bottom of the form.
        if open && !wasOpen {
            view.layoutIfNeeded()
            let fieldRect = venueFieldView.convert(venueFieldView.bounds, to: formScrollView)
            let listRect = venueDropdownView.convert(venueDropdownView.bounds, to: formScrollView)
            formScrollView.scrollRectToVisible(fieldRect.union(listRect).insetBy(dx: 0, dy: -8), animated: true)
        }
    }

    /// Rebuilds the venue section from `venueList`: dropdown rows, Quick chips, and the empty state.
    private func applyVenueList() {
        venueOptions = venueList.compactMap { EventVenueOption(venue: $0) }
        if let selected = selectedVenue, !venueOptions.contains(selected) {
            // Same venue id (e.g. the venue pre-filled while editing a request) → use the list's entry.
            let match = venueOptions.first { $0.id != nil && $0.id == selected.id }
            let editedVenueId = editingRequest?.venueid ?? editingEvent?.venueid
            let isEditedVenue = selected.id != nil && selected.id == editedVenueId
            selectedVenue = match ?? (isEditedVenue ? selected : nil)
        }
        updateVenueValue()

        let quickChips = venueOptions.prefix(venueQuickChipLimit).enumerated().map { index, option -> EventChipButton in
            let chip = EventChipButton(title: option.shortName, style: .tag)
            chip.tag = index
            chip.addTarget(self, action: #selector(venueTagTapped(_:)), for: .touchUpInside)
            return chip
        }
        venueQuickFlowView.setItems(quickChips, leadingCaption: quickChips.isEmpty ? nil : "Quick:")

        let hasVenues = !venueOptions.isEmpty
        venueFieldView.isHidden = !hasVenues
        venueQuickFlowView.isHidden = !hasVenues
        venueHeaderPillView.isHidden = !hasVenues
        venueEmptyStateView.isHidden = hasVenues
        if isVenueDropdownOpen {
            setVenueDropdown(open: hasVenues)
        }
    }

    private func selectVenue(_ venue: EventVenueOption) {
        selectedVenue = venue
        updateVenueValue()
        setVenueDropdown(open: false)
    }

    /// Shows the selected venue's display name, or a placeholder when nothing is selected.
    private func updateVenueValue() {
        venueValueLabel.text = selectedVenue?.displayName ?? "Select a venue"
        venueValueLabel.textColor = selectedVenue == nil ? EventFormPalette.slate400 : EventFormPalette.slate900
    }

    // MARK: - Actions

    @IBAction func backbtn(_ sender: Any) {
        dismiss(animated: true)
    }

    @IBAction func cancelBtnAct(_ sender: Any) {
        dismiss(animated: true)
    }

    @IBAction func venueFieldTapped(_ sender: Any) {
        guard !isScheduleLocked else { return }
        view.endEditing(true)
        setVenueDropdown(open: !isVenueDropdownOpen)
    }

    @IBAction func refreshVenuesTapped(_ sender: Any) {
        getVenueList()
    }

    @IBAction func selectDateTapped(_ sender: Any) {
        guard !isScheduleLocked else { return }
        view.endEditing(true)
        setVenueDropdown(open: false)
        RPicker.selectDate(title: "Select Date",
                           cancelText: "Cancel",
                           datePickerMode: .date,
                           selectedDate: eventDate ?? Date(),
                           minDate: Calendar.current.startOfDay(for: Date()),
                           style: .Inline) { [weak self] date in
            guard let self = self else { return }
            self.eventDate = Calendar.current.startOfDay(for: date)
            self.updateDateLabel()
            self.clearPastTimesForSelectedDate()
            self.reloadTimePresets()
            self.updateTimeLabels()
        }
    }

    @IBAction func fromTimeTapped(_ sender: Any) {
        guard !isScheduleLocked, ensureDateSelected() else { return }
        let minimumStart: Date? = isEventToday ? timeDate(for: earliestStartMinutes) : nil
        pickTime(title: "Select start time", current: fromMinutes, minimum: minimumStart) { [weak self] minutes in
            guard let self = self else { return }
            self.fromMinutes = minutes
            // An end time that is no longer after the new start has to be picked again.
            if let to = self.toMinutes, to <= minutes { self.toMinutes = nil }
        }
    }

    @IBAction func toTimeTapped(_ sender: Any) {
        guard !isScheduleLocked, ensureDateSelected() else { return }
        let minimumEnd: Date?
        if let from = fromMinutes {
            minimumEnd = timeDate(for: from + 1)
        } else {
            minimumEnd = isEventToday ? timeDate(for: earliestStartMinutes) : nil
        }
        pickTime(title: "Select end time", current: toMinutes, minimum: minimumEnd) { [weak self] minutes in
            self?.toMinutes = minutes
        }
    }

    private func pickTime(title: String, current: Int?, minimum: Date?, onSelect: @escaping (Int) -> Void) {
        view.endEditing(true)
        setVenueDropdown(open: false)
        var selected = current.map { timeDate(for: $0) } ?? Date()
        if let minimum = minimum, selected < minimum {
            selected = minimum
        }
        RPicker.selectDate(title: title,
                           cancelText: "Cancel",
                           datePickerMode: .time,
                           selectedDate: selected,
                           minDate: minimum,
                           style: .Wheel) { [weak self] date in
            guard let self = self else { return }
            onSelect(self.minutesFromMidnight(of: date))
            self.updateTimeLabels()
        }
    }

    @objc private func venueTagTapped(_ sender: EventChipButton) {
        guard !isScheduleLocked, sender.tag < venueQuickChipLimit, venueOptions.indices.contains(sender.tag) else { return }
        selectVenue(venueOptions[sender.tag])
    }

    @objc private func timePresetTapped(_ sender: EventChipButton) {
        guard !isScheduleLocked, ensureDateSelected(), timePresets.indices.contains(sender.tag) else { return }
        fromMinutes = timePresets[sender.tag].from
        toMinutes = timePresets[sender.tag].to
        updateTimeLabels()
    }

    @objc private func backgroundTapped() {
        setVenueDropdown(open: false)
        view.endEditing(true)
    }

    /// Validates the form and moves on to recipient selection based on the logged-in role.
    @IBAction func selectRecipientsTapped(_ sender: Any) {
        view.endEditing(true)
        setVenueDropdown(open: false)

        let title = titleTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let description = descriptionTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)

        if title.isEmpty {
            showAlert("Please enter an event title.")
            return
        }
        if description.isEmpty {
            showAlert("Please enter the event description.")
            return
        }
        // Editing a published event: venue, date and time are locked, so only title/description are checked.
        if let event = editingEvent {
            confirmEventUpdate(event, title: title, description: description)
            return
        }
        guard let selected = selectedVenue else {
            showAlert("Please select an event venue.")
            return
        }
        let venue = selected.displayName
        guard let date = eventDate else {
            showAlert("Please select the event date.")
            return
        }
        guard let from = fromMinutes else {
            showAlert("Please select the start time.")
            return
        }
        guard let to = toMinutes else {
            showAlert("Please select the end time.")
            return
        }
        if to <= from {
            showAlert("End time must be after the start time.")
            return
        }
        if timeDate(for: from) < Date() {
            showAlert("Please select a start time later than the current time.")
            return
        }

        guard let venueId = selected.id else {
            showAlert("Unable to check this venue. Please select it again.")
            return
        }

        // Editing an existing request: no recipients step, the booking is updated directly.
        // (CheckVenueAvailability can't exclude this booking, so it would report a clash with itself;
        // UpdateVenueRequest validates the slot on the server.)
        if let request = editingRequest {
            updateVenueRequest(request,
                               title: title,
                               description: description,
                               venueId: venueId,
                               date: date,
                               startTime: timeDate(for: from),
                               endTime: timeDate(for: to))
            return
        }

        // Only move on to recipient selection when the venue is free for this slot.
        checkVenueAvailability(venueId: venueId,
                               date: date,
                               startTime: timeDate(for: from),
                               endTime: timeDate(for: to)) { [weak self] response in
            guard let self = self else { return }
            guard let response = response else {
                self.showAlert("Unable to check venue availability. Please try again.")
                return
            }
            let details = response.data?.first
            let isAvailable = response.Status == 1 && (details?.available ?? false)

            // Prefer the server's display values; fall back to what the user picked.
            let content = VenueAvailabilityPopupViewController.Content(
                isAvailable: isAvailable,
                message: response.Message
                    ?? (isAvailable ? "" : "This venue is not available for the selected time."),
                venueName: details?.venuename ?? venue,
                dateText: details?.displaydate ?? date.dateString("dd MMM yyyy"),
                timeText: details?.displaytime
                    ?? "\(self.timeDate(for: from).dateString("h:mm a")) - \(self.timeDate(for: to).dateString("h:mm a"))",
                clash: details?.clash,
                bookedSlots: details?.bookedslots ?? []
            )
            let popup = VenueAvailabilityPopupViewController.make(content: content)
            popup.onSelectRecipients = { [weak self] in
                guard let self = self else { return }
                self.navigateToRecipients(
                    title: title,
                    description: description,
                    venue: venue,
                    venueId: venueId,
                    date: date,
                    startTime: self.timeDate(for: from),
                    endTime: self.timeDate(for: to)
                )
            }
            self.present(popup, animated: true)
        }
    }

    private func navigateToRecipients(title: String, description: String, venue: String,venueId:Int,
                                      date: Date, startTime: Date, endTime:Date) {
        let dateText = date.dateString("dd/MM/yyyy")
        // Existing recipient screens and the ManageEvents API accept a single event time,
        // so the start time is passed through in the same "hh:mm a" format used elsewhere.
        let startTime = startTime.dateString("hh:mm a")
        let endTime = endTime.dateString("hh:mm a")
        let priority = UserDefaults.standard.string(forKey: DefaultsKeys.priority)

        let destination: UIViewController
        switch priority {
        case "p1":
            let vc = SelectResipientsViewController(nibName: nil, bundle: nil)
            vc.resivre = menuId
            vc.VenuTestField = venue
            vc.DateLabels = dateText
            vc.titlesTextField = title
            vc.discreptionss = description
            vc.EventStartTime = startTime
            vc.EventEndTime = endTime
            vc.EventVenueId = String(venueId)
            vc.strName = strName
            vc.str = str
            vc.is_read_enabled = is_read_enabled
            vc.is_write_enabled = is_write_enabled
            destination = vc
        case "p2":
            let vc = HodSelectResipenceViewController(nibName: nil, bundle: nil)
            vc.venumtextField = venue
            vc.titlesTextField = title
            vc.discreptionss = description
            vc.resivre = menuId
            vc.eventDate = dateText
            vc.EventStartTime = startTime
            vc.EventEndTime = endTime
            vc.EventVenueId = String(venueId)
            vc.strName = strName
            vc.str = str
            vc.is_read_enabled = is_read_enabled
            vc.is_write_enabled = is_write_enabled
            destination = vc
        case "p3":
            let vc = HodRespienViewController(nibName: nil, bundle: nil)
            vc.venumtextField = venue
            vc.titlesTextField = title
            vc.discreptionss = description
            vc.DateLabels = dateText
            vc.resivre = menuId
            vc.EventStartTime = startTime
            vc.EventEndTime = endTime
            vc.EventVenueId = String(venueId)
            vc.strName = strName
            vc.str = str
            vc.is_read_enabled = is_read_enabled
            vc.is_write_enabled = is_write_enabled
            destination = vc
        case "p7":
            let vc = GroupHeadViewController(nibName: nil, bundle: nil)
            vc.venumtextField = venue
            vc.titlesTextField = title
            vc.discreptionss = description
            vc.DateLabels = dateText
            vc.resivre = menuId
            vc.EventStartTime = startTime
            vc.EventEndTime = endTime
            vc.EventVenueId = String(venueId)
            vc.strName = strName
            vc.str = str
            vc.is_read_enabled = is_read_enabled
            vc.is_write_enabled = is_write_enabled
            destination = vc
        default:
            return
        }
        presentFullScreen(destination)
    }

    // MARK: - Keyboard

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardInView = view.convert(keyboardFrame, from: nil)
        let scrollFrame = formScrollView.convert(formScrollView.bounds, to: view)
        let overlap = max(0, scrollFrame.maxY - keyboardInView.minY)

        formScrollView.contentInset.bottom = overlap
        formScrollView.verticalScrollIndicatorInsets.bottom = overlap
        scrollActiveInputIntoView()
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        formScrollView.contentInset.bottom = 0
        formScrollView.verticalScrollIndicatorInsets.bottom = 0
    }

    private func scrollActiveInputIntoView() {
        let activeCard: UIView?
        if titleTextField.isFirstResponder {
            activeCard = titleCardView
        } else if descriptionTextView.isFirstResponder {
            activeCard = descriptionCardView
        } else {
            activeCard = nil
        }
        guard let card = activeCard else { return }
        let target = card.convert(card.bounds, to: formScrollView)
        formScrollView.scrollRectToVisible(target.insetBy(dx: 0, dy: -8), animated: true)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Side menu actions (same destinations as other sender screens)

    func getCurrentViewController() -> UIViewController? {
        guard let rootController = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first?.rootViewController else { return nil }
        var currentController = rootController
        while let presented = currentController.presentedViewController {
            currentController = presented
        }
        return currentController
    }

    @objc func helpRedirect() {
        getCurrentViewController()?.presentFullScreen(HelpViewController(nibName: nil, bundle: nil))
    }

    @objc func termsAndCondition() {
        getCurrentViewController()?.presentFullScreen(MenuTermsViewController(nibName: nil, bundle: nil))
    }

    @objc func faqRedirect() {
        getCurrentViewController()?.presentFullScreen(FaqViewController(nibName: nil, bundle: nil))
    }

    @objc func privacyPolicyRedirect() {
        getCurrentViewController()?.presentFullScreen(PrivacyPolicyViewController(nibName: nil, bundle: nil))
    }

    @objc func changePassowrdVC() {
        getCurrentViewController()?.presentFullScreen(ChangePasswordVC(nibName: nil, bundle: nil))
    }

    @objc func priorityVc() {
        presentFullScreen(PriorityScreenVC(nibName: nil, bundle: nil))
    }

    @objc func logoutPressed() {
        LogoutManager.shared.showLogoutAlert(from: self)
    }
}

// MARK: - CustomTabBarDelegate

@available(iOS 16.0, *)
extension NewEventCreationViewController: CustomTabBarDelegate {
    func didTapSearch() {}

    func didTapSideMenu() {
        sideMenuView.isHidden.toggle()
    }
}

// MARK: - UITextFieldDelegate

@available(iOS 16.0, *)
extension NewEventCreationViewController: UITextFieldDelegate {

    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField === titleTextField {
            setFocused(true, field: titleFieldView, card: titleCardView)
            setVenueDropdown(open: false)
        }
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField === titleTextField {
            setFocused(false, field: titleFieldView, card: titleCardView)
        }
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let current = (textField.text ?? "") as NSString
        return current.replacingCharacters(in: range, with: string).count <= singleLineMaxLength
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - UITextViewDelegate

@available(iOS 16.0, *)
extension NewEventCreationViewController: UITextViewDelegate {

    func textViewDidBeginEditing(_ textView: UITextView) {
        setFocused(true, field: descriptionFieldView, card: descriptionCardView)
        setVenueDropdown(open: false)
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        setFocused(false, field: descriptionFieldView, card: descriptionCardView)
    }

    func textViewDidChange(_ textView: UITextView) {
        updateCharacterCount()
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let updated = (textView.text as NSString).replacingCharacters(in: range, with: text)
        return updated.count <= descriptionMaxLength
    }
}

// MARK: - Venue dropdown table

@available(iOS 16.0, *)
extension NewEventCreationViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        venueOptions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: EventVenueOptionTableViewCell.identifier,
                                                 for: indexPath) as! EventVenueOptionTableViewCell
        cell.configure(with: venueOptions[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectVenue(venueOptions[indexPath.row])
    }
}

// MARK: - UIGestureRecognizerDelegate

@available(iOS 16.0, *)
extension NewEventCreationViewController: UIGestureRecognizerDelegate {

    /// Ignore taps on inputs, buttons and the dropdown itself so they keep working normally.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        if touchedView is UIControl || touchedView is UITextView { return false }
        if touchedView.isDescendant(of: venueDropdownView) || touchedView.isDescendant(of: venueFieldView) {
            return false
        }
        return true
    }
}
