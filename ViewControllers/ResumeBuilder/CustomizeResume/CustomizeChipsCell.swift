//
//  CustomizeChipsCell.swift
//  Vs_GradItCollege
//

import UIKit

/// One chip group ("Technical skills", "Areas of interest", ...) of the "Skills & Interests" section.
class CustomizeChipsCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    @IBOutlet weak var CardView: ResumeCardView!
    @IBOutlet weak var GroupLbl: UILabel!
    @IBOutlet weak var CV: UICollectionView!
    @IBOutlet weak var cvHeight: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!

    static let spacing: CGFloat = 8
    /// Card margin (16 each side) + card padding (14 each side)
    static let horizontalInset: CGFloat = 60

    private var items: [String] = []
    private var selectedItems: Set<String> = []
    private var availableWidth: CGFloat = 0

    var onToggle: ((String) -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear

        GroupLbl.setFont(style: .medium, size: 13)
        GroupLbl.textColor = ResumeColor.text2

        let layout = ResumeLeftAlignedFlowLayout()
        layout.minimumInteritemSpacing = Self.spacing
        layout.minimumLineSpacing = Self.spacing
        CV.collectionViewLayout = layout
        CV.isScrollEnabled = false
        CV.backgroundColor = .clear
        CV.register(UINib(nibName: "CustomizeChipCvCell", bundle: nil), forCellWithReuseIdentifier: "CustomizeChipCvCell")
        CV.delegate = self
        CV.dataSource = self
    }

    /// - Parameter tableWidth: width of the table view, used to work out how the chips wrap.
    func configure(title: String, items: [String], selectedItems: Set<String>, tableWidth: CGFloat, isFirst: Bool, isLast: Bool) {
        GroupLbl.text = title
        self.items = items
        self.selectedItems = selectedItems
        availableWidth = tableWidth - Self.horizontalInset

        CardView.position = isLast ? .bottom : .middle
        topConstraint.constant = isFirst ? 14 : 0
        bottomConstraint.constant = isLast ? 14 : 16

        cvHeight.constant = Self.contentHeight(items: items, selectedItems: selectedItems, width: availableWidth)
        CV.reloadData()
    }

    /// Height the chips need when wrapped into the given width (same maths as ResumeLeftAlignedFlowLayout).
    static func contentHeight(items: [String], selectedItems: Set<String>, width: CGFloat) -> CGFloat {
        guard !items.isEmpty, width > 0 else { return 0 }
        var rows = 1
        var x: CGFloat = 0
        for item in items {
            let w = CustomizeChipCvCell.width(for: item, isSelected: selectedItems.contains(item), maxWidth: width)
            if x > 0 && x + w > width {
                rows += 1
                x = 0
            }
            x += w + spacing
        }
        return CGFloat(rows) * CustomizeChipCvCell.height + CGFloat(rows - 1) * spacing
    }

    // MARK: - Collection view

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CustomizeChipCvCell", for: indexPath) as! CustomizeChipCvCell
        let item = items[indexPath.item]
        cell.configure(title: item, isSelected: selectedItems.contains(item))
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let item = items[indexPath.item]
        let width = CustomizeChipCvCell.width(for: item, isSelected: selectedItems.contains(item), maxWidth: availableWidth)
        return CGSize(width: width, height: CustomizeChipCvCell.height)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onToggle?(items[indexPath.item])
    }
}

/// Flow layout that keeps chips left aligned instead of spreading them across the row.
class ResumeLeftAlignedFlowLayout: UICollectionViewFlowLayout {

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let attributes = super.layoutAttributesForElements(in: rect)?.map({ $0.copy() as! UICollectionViewLayoutAttributes }) else {
            return nil
        }
        var x = sectionInset.left
        var lastY: CGFloat = -1
        for attr in attributes where attr.representedElementCategory == .cell {
            if attr.frame.origin.y != lastY {
                x = sectionInset.left
                lastY = attr.frame.origin.y
            }
            attr.frame.origin.x = x
            x += attr.frame.width + minimumInteritemSpacing
        }
        return attributes
    }
}
