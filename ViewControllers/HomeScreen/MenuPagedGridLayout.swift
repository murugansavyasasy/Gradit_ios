//
//  MenuPagedGridLayout.swift
//  Vs_GradItCollege
//

import UIKit

/// Lays out a single section as horizontally scrolling pages of `columns` x `rows` items.
/// Using one collection view for all pages lets drag and drop move items across pages.
final class MenuPagedGridLayout: UICollectionViewLayout {

    var columns = 4
    var rows = 3 {
        didSet { if rows != oldValue { invalidateLayout() } }
    }
    /// Upper bound for a row's height; rows shrink to fit when the collection view is shorter.
    var maxItemHeight: CGFloat = 110
    /// Empty space on the left and right of every page. The collection view spans the full cell width
    /// (so drags near the screen edge stay inside it), and this keeps the icons inset like other cells.
    var horizontalInset: CGFloat = 0

    private var cache: [UICollectionViewLayoutAttributes] = []
    private var pageCount = 0

    override func prepare() {
        super.prepare()
        guard let cv = collectionView, cv.numberOfSections > 0 else {
            cache = []
            pageCount = 0
            return
        }

        cache.removeAll()
        let count = cv.numberOfItems(inSection: 0)
        let perPage = max(columns * rows, 1)
        let pageWidth = cv.bounds.width
        let itemWidth = (pageWidth - 2 * horizontalInset) / CGFloat(columns)
        let itemHeight = min(maxItemHeight, cv.bounds.height / CGFloat(max(rows, 1)))
        pageCount = Int(ceil(Double(count) / Double(perPage)))

        for i in 0..<count {
            let page = i / perPage
            let position = i % perPage
            let attributes = UICollectionViewLayoutAttributes(forCellWith: IndexPath(item: i, section: 0))
            attributes.frame = CGRect(
                x: CGFloat(page) * pageWidth + horizontalInset + CGFloat(position % columns) * itemWidth,
                y: CGFloat(position / columns) * itemHeight,
                width: itemWidth,
                height: itemHeight
            )
            cache.append(attributes)
        }
    }

    override var collectionViewContentSize: CGSize {
        CGSize(width: CGFloat(pageCount) * (collectionView?.bounds.width ?? 0),
               height: collectionView?.bounds.height ?? 0)
    }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        cache.filter { $0.frame.intersects(rect) }
    }

    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        cache.indices.contains(indexPath.item) ? cache[indexPath.item] : nil
    }

    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        newBounds.size != collectionView?.bounds.size
    }
}
