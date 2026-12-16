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
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
    }

    private let defaults = UserDefaults.standard

    private init() {}

    var hasCompletedOnboarding: Bool {
        get { defaults.bool(forKey: Key.hasCompletedOnboarding) }
        set { defaults.set(newValue, forKey: Key.hasCompletedOnboarding) }
    }
}
