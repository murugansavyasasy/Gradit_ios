//
//  PlacementMenuViewController.swift
//  Vs_GradItCollege
//
//  Student "Placement" hub: loads the options from GET student/placement-menu and shows them as a
//  2-column grid of cards. Tapping a card opens the matching screen, routed by the menu `id`:
//  1 Placement Training, 2 Placement Events, 3 Resume Builder, 4 Placement Feedback.
//  Layout lives in PlacementMenuViewController.xib; colours and icons are applied here.
//

import UIKit

final class PlacementMenuViewController: UIViewController {

    // MARK: - Header
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var heroIconBoxView: UIView!
    @IBOutlet weak var heroIconImageView: UIImageView!
    @IBOutlet weak var heroTitleLabel: UILabel!
    @IBOutlet weak var heroSubtitleLabel: UILabel!

    // MARK: - Content
    @IBOutlet weak var contentContainerView: UIView!
    @IBOutlet weak var accentBarView: UIView!
    @IBOutlet weak var sectionTitleLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!

    /// Empty / error message, shown as the collection view's background (top-level object in the XIB, so strong).
    @IBOutlet var emptyLabel: UILabel!

    private let refreshControl = UIRefreshControl()

    private var menuItems: [PlacementMenuItem] = []

    /// All cards share one height (the tallest card's) so each row lines up like the design.
    private var cardHeight: CGFloat = 0
    private var cardHeightWidth: CGFloat = 0
    private lazy var sizingCell: PlacementMenuCollectionViewCell? = {
        UINib(nibName: PlacementMenuCollectionViewCell.identifier, bundle: nil)
            .instantiate(withOwner: nil, options: nil).first as? PlacementMenuCollectionViewCell
    }()

    private let columns: CGFloat = 2
    private let horizontalInset: CGFloat = 18
    private let interItemSpacing: CGFloat = 14

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light

        setupHeader()
        setupContent()
        setupCollectionView()

        getPlacementMenuApi()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Recalculate card sizes when the width changes (rotation, split view).
        if cardHeightWidth != collectionView.bounds.width {
            collectionView.collectionViewLayout.invalidateLayout()
        }
    }

    // MARK: - Setup

    private func setupHeader() {
        view.backgroundColor = PlacementFeedbackPalette.screenBackground
        headerView.backgroundColor = PlacementFeedbackPalette.navy

        backButton.setImage(UIImage(systemName: "arrow.left",
                                    withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)),
                            for: .normal)
        backButton.tintColor = .white
        backButton.accessibilityLabel = "Back"

        heroIconBoxView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        heroIconBoxView.layer.cornerRadius = 14
        heroIconImageView.image = UIImage(systemName: "briefcase",
                                          withConfiguration: UIImage.SymbolConfiguration(pointSize: 20, weight: .medium))
        heroIconImageView.tintColor = .white
    }

    private func setupContent() {
        contentContainerView.backgroundColor = PlacementFeedbackPalette.screenBackground
        contentContainerView.layer.cornerRadius = 24
        contentContainerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]

        accentBarView.backgroundColor = PlacementFeedbackPalette.indigo
        accentBarView.layer.cornerRadius = 2
        sectionTitleLabel.textColor = PlacementFeedbackPalette.textPrimary
    }

    private func setupCollectionView() {
        collectionView.register(UINib(nibName: PlacementMenuCollectionViewCell.identifier, bundle: nil),
                                forCellWithReuseIdentifier: PlacementMenuCollectionViewCell.identifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        // Room for the card shadows at the edges.
        collectionView.clipsToBounds = false

        refreshControl.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        collectionView.refreshControl = refreshControl

        emptyLabel.textColor = PlacementFeedbackPalette.textMuted
        emptyLabel.isHidden = true
        collectionView.backgroundView = emptyLabel
    }

    // MARK: - Api Call

    func getPlacementMenuApi(isPullToRefresh: Bool = false) {

        APiCallManager.shared.callApi(
            url: APIEndpoints.placementMenu,
            httpMethod: .get,
            isBaseUrl: false,
            queryParam: nil,
            requestBody: nil,
            showLoader: !isPullToRefresh
        ) { [weak self] (result: Result<PlacementMenuResponse, Error>) in

            guard let self = self else { return }
            self.refreshControl.endRefreshing()

            switch result {

            case .success(let response):
                guard response.status == true else {
                    self.showListMessage(response.message.nonEmpty ?? "Unable to load the placement options.")
                    return
                }
                self.menuItems = (response.data ?? []).sorted { ($0.sortOrder ?? .max) < ($1.sortOrder ?? .max) }
                self.reloadMenu()

            case .failure(let error):
                print(error.localizedDescription)
                self.showListMessage("Unable to load the placement options. Please check your connection and pull to refresh.")
            }
        }
    }

    // MARK: - List state

    private func reloadMenu() {
        cardHeightWidth = 0 // content changed, so measure the cards again
        emptyLabel.text = "No placement options available."
        emptyLabel.isHidden = !menuItems.isEmpty
        collectionView.reloadData()
    }

    /// Shows an error only when there's nothing to display; a failed refresh keeps the current options.
    private func showListMessage(_ message: String) {
        if menuItems.isEmpty {
            emptyLabel.text = message
            emptyLabel.isHidden = false
        } else {
            showAlert(message)
        }
    }

    // MARK: - Card sizing

    private func cardWidth(for collectionWidth: CGFloat) -> CGFloat {
        let available = collectionWidth - horizontalInset * 2 - interItemSpacing * (columns - 1)
        return floor(available / columns)
    }

    /// Height of the tallest card at the current width, cached until the width or data changes.
    private func uniformCardHeight(for width: CGFloat) -> CGFloat {
        let collectionWidth = collectionView.bounds.width
        if cardHeightWidth == collectionWidth, cardHeight > 0 {
            return cardHeight
        }
        var tallest: CGFloat = 0
        if let sizingCell = sizingCell {
            for item in menuItems {
                sizingCell.configure(with: item)
                let size = sizingCell.contentView.systemLayoutSizeFitting(
                    CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
                    withHorizontalFittingPriority: .required,
                    verticalFittingPriority: .fittingSizeLevel
                )
                tallest = max(tallest, ceil(size.height))
            }
        }
        cardHeight = max(tallest, 180)
        cardHeightWidth = collectionWidth
        return cardHeight
    }

    // MARK: - Navigation

    /// Opens the screen for the tapped option, matched by the menu `id`.
    private func openMenu(_ item: PlacementMenuItem) {
        let viewController: UIViewController
        switch item.id {
        case 1:
            viewController = PlacementTrainingVC(nibName: nil, bundle: nil)
        case 2:
            viewController = PlacementEventsVC(nibName: nil, bundle: nil)
        case 3:
            viewController = ResumeVC(nibName: nil, bundle: nil)
        case 4:
            viewController = PlacementFeedbackViewController()
        default:
            showAlert("\(item.name ?? "This option") is not available yet.")
            return
        }
        presentFullScreen(viewController)
    }

    // MARK: - Actions

    @objc private func pullToRefresh() {
        getPlacementMenuApi(isPullToRefresh: true)
    }

    @IBAction func backTapped(_ sender: Any) {
        if let navigationController = navigationController, navigationController.viewControllers.first !== self {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

// MARK: - UICollectionViewDataSource

extension PlacementMenuViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        menuItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PlacementMenuCollectionViewCell.identifier,
                                                      for: indexPath) as! PlacementMenuCollectionViewCell
        cell.configure(with: menuItems[indexPath.item])
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension PlacementMenuViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = cardWidth(for: collectionView.bounds.width)
        return CGSize(width: width, height: uniformCardHeight(for: width))
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 8, left: horizontalInset, bottom: 24, right: horizontalInset)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        interItemSpacing
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        interItemSpacing
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        openMenu(menuItems[indexPath.item])
    }
}
