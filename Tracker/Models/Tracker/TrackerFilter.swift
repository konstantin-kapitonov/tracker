//
//  TrackerFilter.swift
//  Tracker
//
//  Created by Капитонов Константин on 16.12.2026.
//

import Foundation

enum TrackerFilter: String, CaseIterable {
    case all
    case today
    case completed
    case incomplete

    var isActive: Bool {
        self == .completed || self == .incomplete
    }

    func matches(isCompleted: Bool) -> Bool {
        switch self {
        case .all, .today: return true
        case .completed: return isCompleted
        case .incomplete: return !isCompleted
        }
    }
}

struct TrackerFilterResult {
    let categories: [TrackerCategory]
    let hasTrackersForDay: Bool
    let completedIDs: Set<UUID>

    init(categories: [TrackerCategory], records: [TrackerRecord], date: Date,
         filter: TrackerFilter, query: String, calendar: Calendar = .current) {
        let weekday = Weekday(rawValue: calendar.component(.weekday, from: date))
        let completed = Set(records.compactMap { record in
            calendar.isDate(record.date, inSameDayAs: date) ? record.trackerID : nil
        })
        var hasScheduled = false
        self.categories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                guard tracker.schedule.isEmpty || weekday.map({ tracker.schedule.contains($0) }) == true else {
                    return false
                }
                hasScheduled = true
                return filter.matches(isCompleted: completed.contains(tracker.id))
                    && (query.isEmpty || tracker.name.localizedCaseInsensitiveContains(query))
            }
            return trackers.isEmpty ? nil : TrackerCategory(name: category.name, trackers: trackers)
        }
        hasTrackersForDay = hasScheduled
        completedIDs = completed
    }
}
