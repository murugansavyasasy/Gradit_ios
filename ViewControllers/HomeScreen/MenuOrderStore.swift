//
//  MenuOrderStore.swift
//  Vs_GradItCollege
//

import Foundation

/// Persists the user's custom home menu order in UserDefaults.
/// The order is stored per college, member and role, as an array of `menu_slug`s.
enum MenuOrderStore {

    private static var key: String? {
        let defaults = UserDefaults.standard
        guard let collegeId = defaults.string(forKey: DefaultsKeys.collegeid),
              let memberId = defaults.string(forKey: DefaultsKeys.memberid),
              let priority = defaults.string(forKey: DefaultsKeys.priority) else { return nil }
        return "menuOrder_\(collegeId)_\(memberId)_\(priority)"
    }

    static func save(_ menus: [menuApiDataDetails]) {
        guard let key else { return }
        UserDefaults.standard.set(menus.map(\.menu_slug), forKey: key)
    }

    /// Sorts the server menus by the saved order.
    /// Menus not in the saved order (newly added by the server) keep their server order at the end;
    /// saved menus the server no longer returns are simply dropped.
    static func apply(to menus: [menuApiDataDetails]) -> [menuApiDataDetails] {
        guard let key, let saved = UserDefaults.standard.stringArray(forKey: key) else { return menus }
        let rank = Dictionary(saved.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
        return menus.enumerated().sorted { a, b in
            let rankA = rank[a.element.menu_slug] ?? .max
            let rankB = rank[b.element.menu_slug] ?? .max
            return rankA != rankB ? rankA < rankB : a.offset < b.offset
        }.map(\.element)
    }
}
