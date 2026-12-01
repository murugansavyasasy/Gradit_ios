//
//  RequestListViewController.swift
//  Vs_GradItCollege
//
//  Event venue requests. Two modes, chosen by the menu flags passed from SenderEventHomePageViewController:
//  - My Requests (`isrequest`): the logged-in user's own requests (GetVenueRequestList), with Edit / Cancel.
//  - Approve Venue (`isapprove`): requests the user can review (GetVenueApprovalList), with Approve / Reject.
//  With both flags a "My Requests | Approve Venue" switcher is shown. Each API returns the complete list;
//  status filtering and filter counts are done locally.
//  Header + advertisement + side menu follow NewEventCreationViewController.
//

import UIKit

@available(iOS 16.0, *)
class RequestListViewController: UIViewController {

    // MARK: - Header & advertisement
    @IBOutlet weak var customTabBar: CustomTabBar!
    @IBOutlet weak var bigImg: UIImageView!
    @IBOutlet weak var smallImg: UIImageView!

    // MARK: - Title & mode switcher
    @IBOutlet weak var screenTitleLabel: UILabel!
    @IBOutlet weak var screenSubtitleLabel: UILabel!
    @IBOutlet weak var modeSwitcherView: RequestModeSwitcherView!

    // MARK: - Content
    @IBOutlet weak var filterCollectionView: UICollectionView!
    @IBOutlet weak var tableView: UITableView!

    /// Empty / error state, shown as the table's background view (top-level object in the XIB, so strong).
    @IBOutlet var stateView: UIView!
    @IBOutlet weak var stateIconContainerView: UIView!
    @IBOutlet weak var stateIconImageView: UIImageView!
    @IBOutlet weak var stateTitleLabel: UILabel!
    @IBOutlet weak var stateSubtitleLabel: UILabel!
    @IBOutlet weak var retryButton: UIButton!

    // MARK: - Side menu (opened from the CustomTabBar profile icon)
    @IBOutlet weak var sideMenuView: UIView!
    @IBOutlet weak var changeRolesView: UIView!
    @IBOutlet weak var faqView: UIView!
    @IBOutlet weak var helpView: UIView!
    @IBOutlet weak var privacyPolicyView: UIView!
    @IBOutlet weak var termsAndConditionView: UIView!
    @IBOutlet weak var changePasswordView: UIView!
    @IBOutlet weak var logoutView: UIView!

    // MARK: - Inputs
    var backGroundImageUrl: String?
    var smallImageUrl: String?
    var addWebUrl: String?
    /// Menu access flags (same values as SenderEventHomePageViewController).
    var isrequest: Bool?
    var isapprove: Bool?
    /// Called after this screen is dismissed (e.g. so the Event home page can refresh its counts).
    var onClose: (() -> Void)?
    /// Switcher counts from GetOverallcountByMenuType (`venuerequests` / `approvevenuerequests`).
    /// Passed in by the Event home page and refreshed here after Approve / Reject / Cancel.
    var venueRequestsCount: Int?
    var approveVenueRequestsCount: Int?

    // MARK: - Data

    /// Everything one mode needs: its complete API list, selected filter and load state.
    private struct ModeState {
        var requests: [VenueRequest] = []
        var selectedStatus: RequestStatus = .all
        var isLoading = false
        var hasLoadedOnce = false
        var loadErrorMessage: String?
    }

    private var modeStates: [RequestListMode: ModeState] = [:]
    private var availableModes: [RequestListMode] = [.myRequests]
    private var currentMode: RequestListMode = .myRequests

    /// Complete API list of the current mode. Never filtered in place.
    var allRequests: [VenueRequest] {
        modeStates[currentMode]?.requests ?? []
    }
    /// Requests of the current mode matching `selectedStatus`; drives the table.
    var filteredRequests: [VenueRequest] = []

    private var selectedStatus: RequestStatus {
        get { modeStates[currentMode]?.selectedStatus ?? .all }
        set { modeStates[currentMode, default: ModeState()].selectedStatus = newValue }
    }

    private let filters = RequestStatus.allCases
    private var statusCounts: [RequestStatus: Int] = [:]
    /// Descriptions the user expanded, keyed by mode + booking id so reuse/filtering never mixes them up.
    private var expandedRequestKeys = Set<String>()

    private var college_id = ""
    private var member_id = ""

    private let refreshControl = UIRefreshControl()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = .priorityColor

        college_id = UserDefaults.standard.string(forKey: DefaultsKeys.collegeid) ?? ""
        member_id = UserDefaults.standard.string(forKey: DefaultsKeys.memberid) ?? ""

        customTabBar.delegate = self
        sideMenuView.isHidden = true

        setupModes()
        setupAdvertisement()
        setupFilters()
        setupTableView()
        setupStateView()
        setupSideMenuGestures()

        applyCurrentMode()
        availableModes.forEach { loadRequests(for: $0) }
        if venueRequestsCount == nil && approveVenueRequestsCount == nil {
            getOverallCounts()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isBeingDismissed {
            onClose?()
        }
    }

    // MARK: - Setup

    /// My Requests when `isrequest`, Approve Venue when `isapprove`; My Requests if neither flag is set.
    private func setupModes() {
        var modes: [RequestListMode] = []
        if isrequest == true { modes.append(.myRequests) }
        if isapprove == true { modes.append(.approvals) }
        availableModes = modes.isEmpty ? [.myRequests] : modes
        currentMode = availableModes[0]
        availableModes.forEach { modeStates[$0] = ModeState() }

        modeSwitcherView.isHidden = availableModes.count < 2
        (modeSwitcherView.superview as? UIStackView)?.setCustomSpacing(14, after: screenSubtitleLabel)
        modeSwitcherView.onSelect = { [weak self] mode in
            self?.selectMode(mode)
        }
    }

    private func setupAdvertisement() {
        bigImg.setAdImage(imageURL: backGroundImageUrl, adURL: addWebUrl, from: self)
        smallImg.setAdImage(imageURL: smallImageUrl,
                            adURL: addWebUrl,
                            placeholder: UIImage(named: "Default_Ad_small"),
                            from: self)
    }

    private func setupFilters() {
        filterCollectionView.register(UINib(nibName: RequestStatusFilterCell.identifier, bundle: nil),
                                      forCellWithReuseIdentifier: RequestStatusFilterCell.identifier)
        filterCollectionView.dataSource = self
        filterCollectionView.delegate = self
        filterCollectionView.showsHorizontalScrollIndicator = false
    }

    private func setupTableView() {
        tableView.register(UINib(nibName: RequestListTableViewCell.identifier, bundle: nil),
                           forCellReuseIdentifier: RequestListTableViewCell.identifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 360
        tableView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 16, right: 0)
        tableView.backgroundColor = RequestListPalette.slate50

        refreshControl.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func setupStateView() {
        stateIconContainerView.layer.cornerRadius = 24
        stateIconContainerView.backgroundColor = RequestListPalette.teal50
        stateIconImageView.tintColor = RequestListPalette.teal700
        stateTitleLabel.textColor = RequestListPalette.slate900
        stateSubtitleLabel.textColor = RequestListPalette.slate500
        (stateIconContainerView.superview as? UIStackView)?.setCustomSpacing(22, after: stateIconContainerView)

        var retryConfig = UIButton.Configuration.filled()
        retryConfig.baseBackgroundColor = .priorityColor
        retryConfig.baseForegroundColor = .white
        retryConfig.cornerStyle = .capsule
        retryConfig.image = UIImage(systemName: "arrow.clockwise",
                                    withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
        retryConfig.imagePadding = 6
        retryConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20)
        var retryTitle = AttributedString("Retry")
        retryTitle.font = .systemFont(ofSize: 15, weight: .semibold)
        retryConfig.attributedTitle = retryTitle
        retryButton.setTitle(nil, for: .normal)
        retryButton.configuration = retryConfig

        stateView.isHidden = true
        tableView.backgroundView = stateView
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

    // MARK: - Modes

    private func selectMode(_ mode: RequestListMode) {
        guard mode != currentMode, availableModes.contains(mode) else { return }
        currentMode = mode
        applyCurrentMode()

        let state = modeStates[mode] ?? ModeState()
        if !state.hasLoadedOnce && !state.isLoading {
            loadRequests(for: mode)
        }
        if !filteredRequests.isEmpty {
            tableView.setContentOffset(CGPoint(x: 0, y: -tableView.adjustedContentInset.top), animated: false)
        }
    }

    /// Refreshes title, switcher, filters and list for `currentMode`.
    private func applyCurrentMode() {
        if availableModes.count > 1 {
            screenTitleLabel.text = "Request List"
        } else {
            screenTitleLabel.text = currentMode == .approvals ? "Approve Venue" : "Request List"
        }
        screenSubtitleLabel.text = currentMode.subtitle
        updateModeSwitcher()
        recalculateCounts()
        filterRequests(for: selectedStatus)
        // Each mode remembers its filter; bring it into view when switching back.
        if selectedStatus != .all, let index = filters.firstIndex(of: selectedStatus) {
            filterCollectionView.scrollToItem(at: IndexPath(item: index, section: 0),
                                              at: .centeredHorizontally, animated: false)
        }
    }

    /// Switcher counts come from GetOverallcountByMenuType (`venuerequests` / `approvevenuerequests`).
    /// Until that is available they fall back to the loaded lists
    /// (My Requests: total requests, Approve Venue: requests waiting for this user's review).
    private func updateModeSwitcher() {
        guard availableModes.count > 1 else { return }
        let counts: [RequestListMode: Int] = [
            .myRequests: venueRequestsCount
                ?? modeStates[.myRequests]?.requests.count ?? 0,
            .approvals: approveVenueRequestsCount
                ?? modeStates[.approvals]?.requests.filter { $0.needsMyReview }.count ?? 0
        ]
        modeSwitcherView.configure(selected: currentMode, counts: counts)
    }

    // MARK: - Api Calls

    /// Same request as SenderEventHomePageViewController.overAllRefName() (Events menu = 9);
    /// only `venuerequests` and `approvevenuerequests` are used here.
    func getOverallCounts() {
        var overall = overAllModal()
        overall.userid = member_id
        overall.menuid = "9"
        overall.collegeid = college_id
        overall.departmentid = UserDefaults.standard.string(forKey: DefaultsKeys.deptid) ?? ""
        overall.sectionid = "0"
        overall.appid = "2"
        overall.priority = UserDefaults.standard.string(forKey: DefaultsKeys.priority) ?? ""

        APiCallManager.shared.callApi(
            url: APIEndpoints.GetOverallcountByMenuType,
            httpMethod: .post,
            queryParam: nil,
            requestBody: overall,
            showLoader: false
        ) { [weak self] (result: Result<overAllResponce, Error>) in

            guard let self = self else { return }

            switch result {

            case .success(let response):
                guard response.Status == 1, let counts = response.data?.first else { return }
                self.venueRequestsCount = Int(counts.venuerequests ?? "")
                self.approveVenueRequestsCount = Int(counts.approvevenuerequests ?? "")
                self.updateModeSwitcher()

            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }

    /// Loads every venue request of the logged-in user. No status parameter: filtering is done locally.
    func getVenueRequestList(isPullToRefresh: Bool = false) {
        loadRequests(for: .myRequests, isPullToRefresh: isPullToRefresh)
    }

    /// Loads every request the logged-in user can review. No status parameter: filtering is done locally.
    func getVenueApprovalList(isPullToRefresh: Bool = false) {
        loadRequests(for: .approvals, isPullToRefresh: isPullToRefresh)
    }

    private func loadRequests(for mode: RequestListMode, isPullToRefresh: Bool = false) {
        guard availableModes.contains(mode), modeStates[mode]?.isLoading != true else {
            if isPullToRefresh { refreshControl.endRefreshing() }
            return
        }
        modeStates[mode, default: ModeState()].isLoading = true

        let listRequest = VenueRequestListModel(
            collegeid: college_id,
            userid: member_id
        )

        APiCallManager.shared.callApi(
            url: mode == .approvals ? APIEndpoints.GetVenueApprovalList : APIEndpoints.GetVenueRequestList,
            httpMethod: .post,
            queryParam: nil,
            requestBody: listRequest,
            showLoader: !isPullToRefresh
        ) { [weak self] (result: Result<RequestListResponse, Error>) in

            guard let self = self else { return }
            self.modeStates[mode, default: ModeState()].isLoading = false
            if mode == self.currentMode {
                self.refreshControl.endRefreshing()
            }

            switch result {

            case .success(let response):
                guard response.Status == 1 else {
                    self.handleLoadFailure(for: mode, message: response.Message.nonEmpty ?? "Unable to load the requests.")
                    return
                }
                self.modeStates[mode, default: ModeState()].requests = response.data ?? []
                self.modeStates[mode, default: ModeState()].hasLoadedOnce = true
                self.modeStates[mode, default: ModeState()].loadErrorMessage = nil
                self.updateModeSwitcher()
                if mode == self.currentMode {
                    self.recalculateCounts()
                    self.filterRequests(for: self.selectedStatus)
                }

            case .failure(let error):
                print(error.localizedDescription)
                self.handleLoadFailure(for: mode,
                                       message: "Unable to load the requests. Please check your connection and try again.")
            }
        }
    }

    /// The first failed load shows an error state with Retry; a failed refresh keeps the existing list and counts.
    private func handleLoadFailure(for mode: RequestListMode, message: String) {
        let hasLoadedOnce = modeStates[mode]?.hasLoadedOnce ?? false
        if hasLoadedOnce {
            guard mode == currentMode else { return }
            let alert = UIAlertController(title: "Couldn't refresh", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
                self?.loadRequests(for: mode)
            })
            present(alert, animated: true)
        } else {
            modeStates[mode, default: ModeState()].loadErrorMessage = message
            if mode == currentMode {
                updateStateView()
            }
        }
    }

    // MARK: - Local filtering & counts

    /// Fills `filteredRequests` from `allRequests` for the selected filter. Never calls the API.
    func filterRequests(for status: RequestStatus) {
        switch status {
        case .all:
            filteredRequests = allRequests
        case .pending, .approved, .rejected, .cancelled, .expired:
            filteredRequests = allRequests.filter { $0.requestStatus == status }
        }
        tableView.reloadData()
        updateStateView()
    }

    /// Counts always come from the complete list, never from `filteredRequests`.
    private func recalculateCounts() {
        statusCounts[.all] = allRequests.count
        for status in filters where status != .all {
            statusCounts[status] = allRequests.filter { $0.requestStatus == status }.count
        }
        filterCollectionView.reloadData()
    }

    private func selectFilter(_ status: RequestStatus) {
        guard status != selectedStatus else { return }
        selectedStatus = status
        filterCollectionView.reloadData()
        if let index = filters.firstIndex(of: status) {
            filterCollectionView.scrollToItem(at: IndexPath(item: index, section: 0),
                                              at: .centeredHorizontally, animated: true)
        }
        filterRequests(for: status)
        if !filteredRequests.isEmpty {
            tableView.setContentOffset(CGPoint(x: 0, y: -tableView.adjustedContentInset.top), animated: false)
        }
    }

    // MARK: - Empty / error state

    private func updateStateView() {
        guard filteredRequests.isEmpty else {
            stateView.isHidden = true
            return
        }

        let state = modeStates[currentMode] ?? ModeState()
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 36, weight: .regular)
        if let message = state.loadErrorMessage, !state.hasLoadedOnce {
            stateIconImageView.image = UIImage(systemName: "exclamationmark.triangle", withConfiguration: iconConfig)
            stateTitleLabel.text = "Couldn't load requests"
            stateSubtitleLabel.text = message
            retryButton.isHidden = false
            stateView.isHidden = false
        } else if state.hasLoadedOnce {
            stateIconImageView.image = UIImage(systemName: "tray.and.arrow.down", withConfiguration: iconConfig)
            stateTitleLabel.text = emptyTitle(for: selectedStatus)
            stateSubtitleLabel.text = emptySubtitle(for: selectedStatus)
            retryButton.isHidden = true
            stateView.isHidden = false
        } else {
            // First load still in progress — the loader is showing.
            stateView.isHidden = true
        }
    }

    private func emptyTitle(for status: RequestStatus) -> String {
        guard currentMode == .approvals else { return status.emptyTitle }
        switch status {
        case .all: return "No requests to review"
        case .pending: return "Nothing waiting for review"
        case .approved, .rejected, .cancelled, .expired: return status.emptyTitle
        }
    }

    private func emptySubtitle(for status: RequestStatus) -> String {
        guard currentMode == .approvals else { return status.emptySubtitle }
        switch status {
        case .all: return "Venue booking requests from your staff will show here."
        case .pending: return "Requests waiting for your approval will show here."
        case .approved: return "Requests you or another admin approved will show here."
        case .rejected: return "Requests that were turned down will show here."
        case .cancelled: return "Requests cancelled by the requester will show here."
        case .expired: return "Requests that weren't decided before the event time will show here."
        }
    }

    // MARK: - Description expansion

    private func expansionKey(for request: VenueRequest) -> String {
        let prefix = currentMode == .approvals ? "review" : "mine"
        if let id = request.bookingid { return "\(prefix)-id-\(id)" }
        return "\(prefix)-req-\(request.title ?? "")|\(request.requestedon ?? "")"
    }

    private func toggleDescription(for request: VenueRequest, in cell: RequestListTableViewCell) {
        let key = expansionKey(for: request)
        if expandedRequestKeys.contains(key) {
            expandedRequestKeys.remove(key)
        } else {
            expandedRequestKeys.insert(key)
        }
        cell.configure(with: request,
                       isExpanded: expandedRequestKeys.contains(key),
                       tableWidth: tableView.bounds.width,
                       mode: currentMode)
        UIView.animate(withDuration: 0.2) {
            self.tableView.performBatchUpdates(nil)
            cell.layoutIfNeeded()
        }
    }

    // MARK: - My Requests actions (PENDING only)

    /// Opens the event form in edit mode; it calls UpdateVenueRequest and reloads this list on success.
    private func editRequest(_ request: VenueRequest) {
        let vc = NewEventCreationViewController(nibName: nil, bundle: nil)
        vc.editingRequest = request
        vc.smallImageUrl = smallImageUrl
        vc.backGroundImageUrl = backGroundImageUrl
        vc.addWebUrl = addWebUrl
        vc.onRequestUpdated = { [weak self] in
            self?.getVenueRequestList()
        }
        presentFullScreen(vc)
    }

    /// Asks for confirmation, then cancels the booking.
    private func cancelRequest(_ request: VenueRequest) {
        guard let bookingId = request.bookingid else {
            showAlert("Unable to cancel this request. Please try again.")
            return
        }
        let title = request.title.nonEmpty.map { "\"\($0)\"" } ?? "this request"
        let alert = UIAlertController(title: "Cancel request?",
                                      message: "Are you sure you want to cancel \(title)? The event will not be published.",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Keep request", style: .cancel))
        alert.addAction(UIAlertAction(title: "Cancel request", style: .destructive) { [weak self] _ in
            self?.cancelVenueRequest(bookingId: bookingId)
        })
        present(alert, animated: true)
    }

    func cancelVenueRequest(bookingId: Int) {
        let cancelRequest = VenueRequestIdModel(
            collegeid: college_id,
            userid: member_id,
            bookingid: String(bookingId)
        )

        APiCallManager.shared.callApi(
            url: APIEndpoints.CancelVenueRequest,
            httpMethod: .post,
            queryParam: nil,
            requestBody: cancelRequest
        ) { [weak self] (result: Result<VenueRequestActionResponse, Error>) in

            guard let self = self else { return }

            switch result {

            case .success(let response):
                guard response.Status == 1 else {
                    self.showAlert(response.Message.nonEmpty ?? "Unable to cancel this request. Please try again.")
                    return
                }
                self.showAlert(response.Message.nonEmpty ?? "Booking cancelled.")
                // Reload so the card moves to Cancelled and the counts update.
                self.reloadAfterDecision()

            case .failure(let error):
                print(error.localizedDescription)
                self.showAlert("Unable to cancel this request. Please check your connection and try again.")
            }
        }
    }

    // MARK: - Approve Venue actions (PENDING + canapprove / canreject)

    private func approveRequest(_ request: VenueRequest) {
        let popup = VenueApprovePopupViewController.make(request: request)
        popup.onConfirm = { [weak self, weak popup] in
            guard let self = self, let popup = popup else { return }
            self.approveVenueRequest(request, popup: popup)
        }
        present(popup, animated: true)
    }

    private func rejectRequest(_ request: VenueRequest) {
        let popup = VenueRejectPopupViewController.make(request: request)
        popup.onSubmit = { [weak self, weak popup] reason in
            guard let self = self, let popup = popup else { return }
            self.rejectVenueRequest(request, reason: reason, popup: popup)
        }
        present(popup, animated: true)
    }

    func approveVenueRequest(_ request: VenueRequest, popup: VenueApprovePopupViewController) {
        guard let bookingId = request.bookingid else {
            popup.showFailure("Unable to approve this request. Please try again.")
            return
        }
        let approveRequest = VenueRequestIdModel(
            collegeid: college_id,
            userid: member_id,
            bookingid: String(bookingId)
        )

        popup.setLoading(true)
        APiCallManager.shared.callApi(
            url: APIEndpoints.ApproveVenueRequest,
            httpMethod: .post,
            queryParam: nil,
            requestBody: approveRequest
        ) { [weak self, weak popup] (result: Result<VenueRequestActionResponse, Error>) in

            popup?.setLoading(false)

            switch result {

            case .success(let response):
                guard response.Status == 1 else {
                    popup?.showFailure(response.Message.nonEmpty ?? "Unable to approve this request. Please try again.")
                    return
                }
                popup?.showApproved(result: response.data?.first)
                // The card moves to Approved; overlapping requests may have been auto-rejected.
                self?.reloadAfterDecision()

            case .failure(let error):
                print(error.localizedDescription)
                popup?.showFailure("Unable to approve this request. Please check your connection and try again.")
            }
        }
    }

    func rejectVenueRequest(_ request: VenueRequest, reason: String, popup: VenueRejectPopupViewController) {
        guard let bookingId = request.bookingid else {
            popup.showFailure("Unable to reject this request. Please try again.")
            return
        }
        let rejectRequest = RejectVenueRequestModel(
            collegeid: college_id,
            userid: member_id,
            bookingid: String(bookingId),
            reason: reason
        )

        popup.setLoading(true)
        APiCallManager.shared.callApi(
            url: APIEndpoints.RejectVenueRequest,
            httpMethod: .post,
            queryParam: nil,
            requestBody: rejectRequest
        ) { [weak self, weak popup] (result: Result<VenueRequestActionResponse, Error>) in

            popup?.setLoading(false)

            switch result {

            case .success(let response):
                guard response.Status == 1 else {
                    popup?.showFailure(response.Message.nonEmpty ?? "Unable to reject this request. Please try again.")
                    return
                }
                let message = response.Message.nonEmpty ?? "Request rejected."
                popup?.dismiss(animated: true) {
                    self?.showAlert(message)
                }
                self?.reloadAfterDecision()

            case .failure(let error):
                print(error.localizedDescription)
                popup?.showFailure("Unable to reject this request. Please check your connection and try again.")
            }
        }
    }

    /// Reloads every loaded list so statuses and counts update in place
    /// (an approval can auto-reject other requests, including the user's own).
    private func reloadAfterDecision() {
        for mode in availableModes where modeStates[mode]?.hasLoadedOnce == true {
            loadRequests(for: mode)
        }
        getOverallCounts()
    }

    // MARK: - Actions

    @objc private func pullToRefresh() {
        loadRequests(for: currentMode, isPullToRefresh: true)
    }

    @IBAction func retryTapped(_ sender: Any) {
        modeStates[currentMode, default: ModeState()].loadErrorMessage = nil
        updateStateView()
        loadRequests(for: currentMode)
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
extension RequestListViewController: CustomTabBarDelegate {
    func didTapSearch() {}

    func didTapSideMenu() {
        sideMenuView.isHidden.toggle()
    }
}

// MARK: - Status filters

@available(iOS 16.0, *)
extension RequestListViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        filters.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RequestStatusFilterCell.identifier,
                                                      for: indexPath) as! RequestStatusFilterCell
        let status = filters[indexPath.item]
        cell.configure(status: status, count: statusCounts[status] ?? 0, isSelected: status == selectedStatus)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let status = filters[indexPath.item]
        return RequestStatusFilterCell.size(for: status, count: statusCounts[status] ?? 0)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectFilter(filters[indexPath.item])
    }
}

// MARK: - Request list

@available(iOS 16.0, *)
extension RequestListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredRequests.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: RequestListTableViewCell.identifier,
                                                 for: indexPath) as! RequestListTableViewCell
        let request = filteredRequests[indexPath.row]
        cell.configure(with: request,
                       isExpanded: expandedRequestKeys.contains(expansionKey(for: request)),
                       tableWidth: tableView.bounds.width,
                       mode: currentMode)

        cell.onToggleDescription = { [weak self, weak cell] in
            guard let self = self, let cell = cell else { return }
            self.toggleDescription(for: request, in: cell)
        }
        switch currentMode {
        case .myRequests:
            cell.onEditRequest = { [weak self] in
                self?.editRequest(request)
            }
            cell.onCancelRequest = { [weak self] in
                self?.cancelRequest(request)
            }
        case .approvals:
            cell.onApproveRequest = { [weak self] in
                self?.approveRequest(request)
            }
            cell.onRejectRequest = { [weak self] in
                self?.rejectRequest(request)
            }
        }
        return cell
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        if scrollView === tableView, !sideMenuView.isHidden {
            sideMenuView.isHidden = true
        }
    }
}
