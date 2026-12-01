//
//  MenuTVCell.swift
//  Vs_GradItCollege
//
//  Created by Lakshmanan on 05/08/26.
//

import UIKit

@available(iOS 16.0, *)
class MenuTVCell: UITableViewCell, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDragDelegate, UICollectionViewDropDelegate {
   
    @IBOutlet weak var sideIndicater: UILabel!
    @IBOutlet weak var headerLbl: UILabel!
    @IBOutlet weak var editBtn: UIButton!
    @IBOutlet weak var saveBtn: UIButton!
    @IBOutlet weak var cancelBtn: UIButton!
    @IBOutlet weak var cv: UICollectionView!
    @IBOutlet weak var pageControl: UIPageControl!
    
    /// Menus in the order currently shown (the draft order while editing).
    var menuList: [menuApiDataDetails] = []
    /// Last saved order, restored when the user taps Cancel.
    private var savedOrder: [menuApiDataDetails] = []
    private(set) var isEditingMenu = false
    var priority: String? = UserDefaults.standard.string(forKey: DefaultsKeys.priority)
    
    private let gridLayout: MenuPagedGridLayout = {
        let layout = MenuPagedGridLayout()
        // Matches the collection view's -10 leading/trailing constraints in the xib.
        layout.horizontalInset = 10
        return layout
    }()
    private let wiggleKey = "menuWiggle"
    /// Turns the page when a dragged icon is held near the left/right edge of the grid.
    private var edgePageTimer: Timer?
    private let edgePagingInset: CGFloat = 40
    /// Last drag position in window coordinates, used to keep paging while the finger rests at a screen edge.
    private var lastDragWindowX: CGFloat?
    
    /// Called with the draft order when editing starts and after every move; `nil` when editing is cancelled.
    var onDraftChanged: (([menuApiDataDetails]?) -> Void)?
    /// Called with the new order when the user taps Save.
    var onSave: (([menuApiDataDetails]) -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
       
        self.priority = UserDefaults.standard.string(forKey: DefaultsKeys.priority)
        
        sideIndicater.clipsToBounds = true
        sideIndicater.layer.cornerRadius = sideIndicater.frame.width/2
        for button in [editBtn, saveBtn, cancelBtn] {
            button?.layer.cornerRadius = 15
            button?.layer.borderWidth = 1
            button?.layer.borderColor = UIColor.tintColor.withAlphaComponent(0.13).cgColor
        }
        
        cv.collectionViewLayout = gridLayout
        cv.register(UINib(nibName: "MenuCVCell", bundle: nil), forCellWithReuseIdentifier: "MenuCVCell")
        cv.delegate = self
        cv.dataSource = self
        cv.dragDelegate = self
        cv.dropDelegate = self
        cv.reorderingCadence = .immediate
        cv.dragInteractionEnabled = false
        
        pageControl.currentPageIndicatorTintColor = .priorityColor
    }
    
    /// - Parameters:
    ///   - data: The saved menu order.
    ///   - draft: The in-progress order while editing, or `nil` when not editing.
    func configure(with data: [menuApiDataDetails], draft: [menuApiDataDetails]? = nil) {
        
        self.savedOrder = data
        self.menuList = draft ?? data
        
        // Matches the row heights in NewHomescreenVC (2 rows below 9 menus, otherwise 3).
        gridLayout.rows = menuList.count < 9 ? 2 : 3
        
        let perPage = gridLayout.columns * gridLayout.rows
        pageControl.numberOfPages = Int(ceil(Double(menuList.count) / Double(perPage)))
        pageControl.hidesForSinglePage = true
        
        setMenuEditing(draft != nil)
        cv.reloadData()
        cv.layoutIfNeeded()
        let maxPage = max(pageControl.numberOfPages - 1, 0)
        let page = min(pageControl.currentPage, maxPage)
        cv.setContentOffset(CGPoint(x: CGFloat(page) * cv.bounds.width, y: 0), animated: false)
        pageControl.currentPage = page
    }
    
    // MARK: - Header actions
    
    @IBAction func editAct(_ sender: Any) {
        setMenuEditing(true)
        onDraftChanged?(menuList)
    }
    
    @IBAction func cancelAct(_ sender: Any) {
        menuList = savedOrder
        setMenuEditing(false)
        cv.reloadData()
        onDraftChanged?(nil)
    }
    
    @IBAction func saveAct(_ sender: Any) {
        savedOrder = menuList
        setMenuEditing(false)
        onSave?(menuList)
    }
    
    private func setMenuEditing(_ editing: Bool) {
        isEditingMenu = editing
        editBtn.isHidden = editing
        saveBtn.isHidden = !editing
        cancelBtn.isHidden = !editing
        cv.dragInteractionEnabled = editing
        for cell in cv.visibleCells {
            setWiggle(editing, on: cell)
        }
        UIAccessibility.post(notification: .layoutChanged, argument: editing ? saveBtn : editBtn)
    }
    
    /// Small rotation animation that shows the menu is in edit mode.
    private func setWiggle(_ on: Bool, on cell: UICollectionViewCell) {
        let layer = cell.contentView.layer
        guard on else {
            layer.removeAnimation(forKey: wiggleKey)
            return
        }
        guard layer.animation(forKey: wiggleKey) == nil else { return }
        let wiggle = CABasicAnimation(keyPath: "transform.rotation.z")
        wiggle.fromValue = -0.03
        wiggle.toValue = 0.03
        wiggle.duration = 0.12
        wiggle.autoreverses = true
        wiggle.repeatCount = .infinity
        wiggle.timeOffset = Double.random(in: 0...0.12)
        layer.add(wiggle, forKey: wiggleKey)
    }
    
    // MARK: - Paging
    
    @IBAction func pageChanged(_ sender: UIPageControl) {
        cv.setContentOffset(CGPoint(x: CGFloat(sender.currentPage) * cv.bounds.width, y: 0), animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == cv, cv.bounds.width > 0 else { return }
        pageControl.currentPage = Int(round(scrollView.contentOffset.x / cv.bounds.width))
    }
    
    /// While dragging, holding near the left or right edge of the visible page moves to the adjacent page,
    /// keeping the finger inside the grid so the drop lands on the new page.
    private func handleEdgePaging(for session: UIDropSession) {
        guard let window = cv.window else { return }
        let x = session.location(in: window).x
        lastDragWindowX = x
        
        guard edgeDirection(forWindowX: x) != 0 else {
            cancelEdgePaging()
            return
        }
        scheduleEdgePageTurn()
    }
    
    /// -1 near the left screen edge, 1 near the right screen edge, otherwise 0.
    /// Measured against the window rather than the grid, so it works right up to the physical screen edge
    /// regardless of how far the grid itself extends.
    private func edgeDirection(forWindowX x: CGFloat) -> Int {
        guard let windowWidth = cv.window?.bounds.width else { return 0 }
        return x < edgePagingInset ? -1 : (x > windowWidth - edgePagingInset ? 1 : 0)
    }
    
    private func scheduleEdgePageTurn() {
        guard edgePageTimer == nil else { return }
        
        let timer = Timer(timeInterval: 0.6, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.edgePageTimer = nil
            
            let width = self.cv.bounds.width
            guard width > 0, let x = self.lastDragWindowX else { return }
            let direction = self.edgeDirection(forWindowX: x)
            guard direction != 0 else { return }
            
            let current = Int(round(self.cv.contentOffset.x / width))
            let target = min(max(current + direction, 0), max(self.pageControl.numberOfPages - 1, 0))
            guard target != current else { return }
            self.cv.setContentOffset(CGPoint(x: CGFloat(target) * width, y: 0), animated: true)
            
            // Drop updates only arrive when the finger moves, so keep paging while it rests at the edge.
            self.scheduleEdgePageTurn()
        }
        // `.common` so the timer also fires while the run loop is tracking the drag.
        RunLoop.main.add(timer, forMode: .common)
        edgePageTimer = timer
    }
    
    private func cancelEdgePaging() {
        edgePageTimer?.invalidate()
        edgePageTimer = nil
        lastDragWindowX = nil
    }
    
    /// Leaves edit mode without saving, restoring the last saved order.
    func cancelEditing() {
        guard isEditingMenu else { return }
        cancelAct(self)
    }
    
    /// Auto-scrolling during a drag can stop between pages, so snap to the nearest page.
    private func snapToNearestPage() {
        guard cv.bounds.width > 0 else { return }
        let maxPage = max(pageControl.numberOfPages - 1, 0)
        let page = min(max(Int(round(cv.contentOffset.x / cv.bounds.width)), 0), maxPage)
        cv.setContentOffset(CGPoint(x: CGFloat(page) * cv.bounds.width, y: 0), animated: true)
    }
    
    // MARK: - Data source
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        menuList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        guard let cell = cv.dequeueReusableCell(withReuseIdentifier: "MenuCVCell", for: indexPath) as? MenuCVCell else{
            return UICollectionViewCell()
        }
        
        let menu = menuList[indexPath.item]
        
        cell.menuNameLbl.text = menu.menu_name
        
        if let iconName = Self.menuIconMapping[menu.menu_slug] {
            cell.iconImageview.image = UIImage(systemName: iconName)
        }else{
            cell.iconImageview.image = UIImage(named: String(menu.menu_slug))
        }
        
        cell.iconImageview.tintColor = colorForPriority()
        
        return cell
    }
    
    // MARK: - Delegate
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        // Animations are removed when a cell leaves the window, so re-apply on display.
        setWiggle(isEditingMenu, on: cell)
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        !isEditingMenu
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        openMenu(at: indexPath)
    }
    
    // MARK: - Drag and drop
    
    func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        guard isEditingMenu, indexPath.item < menuList.count else { return [] }
        let item = UIDragItem(itemProvider: NSItemProvider())
        item.localObject = menuList[indexPath.item].menu_slug
        return [item]
    }
    
    func collectionView(_ collectionView: UICollectionView, dragPreviewParametersForItemAt indexPath: IndexPath) -> UIDragPreviewParameters? {
        previewParameters(for: indexPath)
    }
    
    func collectionView(_ collectionView: UICollectionView, dropPreviewParametersForItemAt indexPath: IndexPath) -> UIDragPreviewParameters? {
        previewParameters(for: indexPath)
    }
    
    private func previewParameters(for indexPath: IndexPath) -> UIDragPreviewParameters? {
        guard let cell = cv.cellForItem(at: indexPath) else { return nil }
        let parameters = UIDragPreviewParameters()
        parameters.backgroundColor = .clear
        parameters.visiblePath = UIBezierPath(roundedRect: cell.bounds, cornerRadius: 12)
        return parameters
    }
    
    func collectionView(_ collectionView: UICollectionView, canHandle session: UIDropSession) -> Bool {
        // Only accept drags that started in this grid.
        session.localDragSession != nil
    }
    
    func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
        guard isEditingMenu, collectionView.hasActiveDrag else {
            return UICollectionViewDropProposal(operation: .forbidden)
        }
        handleEdgePaging(for: session)
        return UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
    }
    
    func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: UICollectionViewDropCoordinator) {
        guard let item = coordinator.items.first,
              let source = item.sourceIndexPath,
              !menuList.isEmpty else { return }
        
        let lastIndex = menuList.count - 1
        let destination = IndexPath(item: min(coordinator.destinationIndexPath?.item ?? lastIndex, lastIndex), section: 0)
        
        cv.performBatchUpdates {
            let moved = menuList.remove(at: source.item)
            menuList.insert(moved, at: destination.item)
            cv.moveItem(at: source, to: destination)
        }
        coordinator.drop(item.dragItem, toItemAt: destination)
        onDraftChanged?(menuList)
    }
    
    func collectionView(_ collectionView: UICollectionView, dropSessionDidExit session: UIDropSession) {
        // If the finger left the grid at a screen edge, keep turning pages; the user can move back in to drop.
        if let x = lastDragWindowX, edgeDirection(forWindowX: x) != 0 { return }
        cancelEdgePaging()
    }
    
    func collectionView(_ collectionView: UICollectionView, dropSessionDidEnd session: UIDropSession) {
        cancelEdgePaging()
        snapToNearestPage()
    }
    
    func collectionView(_ collectionView: UICollectionView, dragSessionDidEnd session: UIDragSession) {
        cancelEdgePaging()
        snapToNearestPage()
    }
}
