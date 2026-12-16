//
//  TrackersSnapshotTests.swift
//  TrackerTests
//
//  Created by Капитонов Константин on 16.12.2026.
//

import SnapshotTesting
import UIKit
import XCTest
@testable import Tracker

// Эталоны записаны на iPhone 18 Pro с iOS 27.2, язык и регион заданы в схеме Tracker.
@MainActor
final class TrackersSnapshotTests: XCTestCase {
    func testEmptyTrackers() {
        checkMainScreen(categories: [], records: [])
    }

    func testPopulatedTrackers() {
        let daily = Set(Weekday.allCases)
        let water = Tracker(id: UUID(), name: "Поливать растения", color: .colorSelection5,
                            emoji: "❤️", schedule: daily)
        let book = Tracker(id: UUID(), name: "Читать перед сном", color: .colorSelection3,
                           emoji: "🤔", schedule: daily)
        let walk = Tracker(id: UUID(), name: "Гулять в парке", color: .colorSelection2,
                           emoji: "🥦", schedule: daily)
        let categories = [
            TrackerCategory(name: "Домашний уют", trackers: [water, book]),
            TrackerCategory(name: "Здоровье", trackers: [walk])
        ]
        checkMainScreen(categories: categories, records: [TrackerRecord(trackerID: water.id, date: date)])
    }

    private let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 14))!

    private func checkMainScreen(categories: [TrackerCategory], records: [TrackerRecord], testName: String = #function) {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let trackers = TrackersViewController(
                date: date,
                filter: .all,
                dataSource: .fixed(categories: categories, records: records)
            )
            let screen = MainTabBarController(trackers: trackers)
            let traits = UITraitCollection(userInterfaceStyle: style)
            assertSnapshot(
                of: screen,
                as: .image(on: .iPhoneX, drawHierarchyInKeyWindow: true, traits: traits),
                named: style == .light ? "light" : "dark",
                testName: testName
            )
        }
    }
}
