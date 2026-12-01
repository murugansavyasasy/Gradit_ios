//
//  PlacementFeedbackViewController.swift
//  Vs_GradItCollege
//
//  Student "Placement Feedback" screen: lists the student's feedback (GET student/feedback/list)
//  with the latest reply, and opens CreatePlacementFeedbackViewController from the
//  "Create Feedback" button to post a new one.
//  Layout lives in PlacementFeedbackViewController.xib; colours and icons are applied here.
//

import UIKit

final class PlacementFeedbackViewController: UIViewController {

    // MARK: - Header
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var accentLineView: UIView!

    // MARK: - Content
    @IBOutlet weak var accentBarView: UIView!
    @IBOutlet weak var sectionTitleLabel: UILabel!
    @IBOutlet weak var entriesLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var createButton: UIButton!

    /// Empty / error message, shown as the table's background view (top-level object in the XIB, so strong).
    @IBOutlet var emptyLabel: UILabel!

    private let refreshControl = UIRefreshControl()

    private var feedbackList: [PlacementFeedback] = []
    /// Logged-in student's member id, sent as `studentId`.
    private var studentId = ""

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = PlacementFeedbackPalette.screenBackground

        studentId = UserDefaults.standard.string(forKey: DefaultsKeys.memberid) ?? ""

        setupHeader()
        setupTableView()
        setupCreateButton()
        updateEntriesCount()

        getFeedbackListApi()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    // MARK: - Setup

    private func setupHeader() {
        headerView.backgroundColor = PlacementFeedbackPalette.navy
        accentLineView.backgroundColor = PlacementFeedbackPalette.headerAccent
        backButton.setImage(UIImage(systemName: "arrow.left",
                                    withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)),
                            for: .normal)
        backButton.tintColor = .white
        backButton.accessibilityLabel = "Back"

        accentBarView.backgroundColor = PlacementFeedbackPalette.indigo
        accentBarView.layer.cornerRadius = 2
        sectionTitleLabel.textColor = PlacementFeedbackPalette.textPrimary
        entriesLabel.textColor = PlacementFeedbackPalette.textBody
    }

    private func setupTableView() {
        tableView.register(UINib(nibName: PlacementFeedbackTableViewCell.identifier, bundle: nil),
                           forCellReuseIdentifier: PlacementFeedbackTableViewCell.identifier)
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 200
        // Bottom inset keeps the last card clear of the floating "Create Feedback" button.
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 96, right: 0)

        refreshControl.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl

        emptyLabel.textColor = PlacementFeedbackPalette.textMuted
        emptyLabel.isHidden = true
        tableView.backgroundView = emptyLabel
    }

    private func setupCreateButton() {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = PlacementFeedbackPalette.navy
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        config.image = UIImage(systemName: "plus",
                               withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold))
        config.imagePadding = 10
        config.contentInsets = NSDirectionalEdgeInsets(top: 15, leading: 22, bottom: 15, trailing: 24)
        var title = AttributedString("Create Feedback")
        title.font = .systemFont(ofSize: 16, weight: .semibold)
        config.attributedTitle = title
        createButton.setTitle(nil, for: .normal)
        createButton.configuration = config

        createButton.layer.shadowColor = UIColor.black.cgColor
        createButton.layer.shadowOpacity = 0.25
        createButton.layer.shadowOffset = CGSize(width: 0, height: 6)
        createButton.layer.shadowRadius = 10
    }

    // MARK: - Api Call

    func getFeedbackListApi(isPullToRefresh: Bool = false) {

        let param: [String: String] = [
            "studentId": studentId
        ]

        APiCallManager.shared.callApi(
            url: APIEndpoints.placementFeedbackList,
            httpMethod: .get,
            isBaseUrl: false,
            queryParam: param,
            requestBody: nil,
            showLoader: !isPullToRefresh
        ) { [weak self] (result: Result<PlacementFeedbackListResponse, Error>) in

            guard let self = self else { return }
            self.refreshControl.endRefreshing()

            switch result {

            case .success(let response):
                guard response.status == true else {
                    self.showListMessage(response.message.nonEmpty ?? "Unable to load your feedback.")
                    return
                }
                self.feedbackList = response.data ?? []
                self.reloadList()

            case .failure(let error):
                print(error.localizedDescription)
                self.showListMessage("Unable to load your feedback. Please check your connection and pull to refresh.")
            }
        }
    }

    // MARK: - List state

    private func reloadList() {
        updateEntriesCount()
        emptyLabel.text = "You haven't shared any feedback yet.\nTap \"Create Feedback\" to share one."
        emptyLabel.isHidden = !feedbackList.isEmpty
        tableView.reloadData()
    }

    /// Shows an error only when there's nothing to display; a failed refresh keeps the current list.
    private func showListMessage(_ message: String) {
        if feedbackList.isEmpty {
            emptyLabel.text = message
            emptyLabel.isHidden = false
        } else {
            showAlert(message)
        }
    }

    private func updateEntriesCount() {
        let count = feedbackList.count
        entriesLabel.text = count == 1 ? "1 entry" : "\(count) entries"
    }

    // MARK: - Actions

    @objc private func pullToRefresh() {
        getFeedbackListApi(isPullToRefresh: true)
    }

    @IBAction func createFeedbackTapped(_ sender: Any) {
        let vc = CreatePlacementFeedbackViewController()
        vc.onFeedbackAdded = { [weak self] feedback in
            guard let self = self else { return }
            self.feedbackList.insert(feedback, at: 0)
            self.reloadList()
            self.tableView.setContentOffset(CGPoint(x: 0, y: -self.tableView.adjustedContentInset.top), animated: true)
        }
        present(vc, animated: true)
    }

    @IBAction func backTapped(_ sender: Any) {
        if let navigationController = navigationController, navigationController.viewControllers.first !== self {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

// MARK: - UITableViewDataSource

extension PlacementFeedbackViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        feedbackList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: PlacementFeedbackTableViewCell.identifier,
                                                 for: indexPath) as! PlacementFeedbackTableViewCell
        cell.configure(with: feedbackList[indexPath.row])
        return cell
    }
}
