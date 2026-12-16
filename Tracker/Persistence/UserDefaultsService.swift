//
//  UserDefaultsService.swift
//  Tracker
//
//  Created by Капитонов Константин on 16.12.2026.
//

import Foundation

final class UserDefaultsService {
    static let shared = UserDefaultsService()

    private enum Key {
        static let trackerFilter = "trackerFilter"
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
    }

    private let defaults = UserDefaults.standard

    private init() {}

    var trackerFilter: TrackerFilter {
        get {
            guard let value = defaults.string(forKey: Key.trackerFilter),
                  let filter = TrackerFilter(rawValue: value), filter.isActive else { return .all }
            return filter
        }
        set {
            defaults.set(newValue.isActive ? newValue.rawValue : nil, forKey: Key.trackerFilter)
        }
    }

    var hasCompletedOnboarding: Bool {
        get { defaults.bool(forKey: Key.hasCompletedOnboarding) }
        set { defaults.set(newValue, forKey: Key.hasCompletedOnboarding) }
    }
}
