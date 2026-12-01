//
//  PlacementMenuStyle.swift
//  Vs_GradItCollege
//
//  Icon and colours for each Placement menu option, keyed by the menu `id` from student/placement-menu.
//

import UIKit

struct PlacementMenuStyle {
    let iconName: String
    let tint: UIColor
    let background: UIColor

    /// 1 Training, 2 Events, 3 Resume Builder, 4 Feedback; anything else gets a neutral style.
    static func style(for id: Int?) -> PlacementMenuStyle {
        switch id {
        case 1:
            return PlacementMenuStyle(iconName: "rectangle.inset.filled.and.person.filled",
                                      tint: UIColor(placementHex: 0x2E3A8C),
                                      background: UIColor(placementHex: 0xE8EDFB))
        case 2:
            return PlacementMenuStyle(iconName: "calendar.badge.checkmark",
                                      tint: UIColor(placementHex: 0xB4531F),
                                      background: UIColor(placementHex: 0xFBEBDD))
        case 3:
            return PlacementMenuStyle(iconName: "person.text.rectangle",
                                      tint: UIColor(placementHex: 0x2F6B4A),
                                      background: UIColor(placementHex: 0xE3F1E8))
        case 4:
            return PlacementMenuStyle(iconName: "star.bubble",
                                      tint: UIColor(placementHex: 0x6D35C9),
                                      background: UIColor(placementHex: 0xEEE6FB))
        default:
            return PlacementMenuStyle(iconName: "square.grid.2x2",
                                      tint: UIColor(placementHex: 0x374151),
                                      background: UIColor(placementHex: 0xEEF0F3))
        }
    }
}

fileprivate extension UIColor {
    convenience init(placementHex hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}
