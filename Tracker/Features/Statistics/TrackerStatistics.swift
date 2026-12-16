//
//  TrackerStatistics.swift
//  Tracker
//
//  Created by Капитонов Константин on 16.12.2026.
//

import Foundation

struct TrackerStatistics {
    let bestStreak: Int
    let perfectDays: Int
    let completed: Int
    let dailyAverage: Int

    init(trackers: [Tracker], records: [TrackerRecord], calendar: Calendar = .current) {
        let days = Dictionary(grouping: records) { calendar.startOfDay(for: $0.date) }
        completed = records.count
        dailyAverage = days.isEmpty ? 0 : Int((Double(completed) / Double(days.count)).rounded())

        // Для прошлых дней доступно только текущее расписание трекеров.
        var scheduled: [Weekday: Set<UUID>] = [:]
        for tracker in trackers {
            for day in Weekday.allCases where tracker.schedule.isEmpty || tracker.schedule.contains(day) {
                scheduled[day, default: []].insert(tracker.id)
            }
        }

        var perfect = 0
        var longest = 0
        var streak = 0
        var previous: Date?
        for date in days.keys.sorted() {
            if let previous, calendar.date(byAdding: .day, value: 1, to: previous) == date {
                streak += 1
            } else {
                streak = 1
            }
            previous = date
            longest = max(longest, streak)

            guard let weekday = Weekday(rawValue: calendar.component(.weekday, from: date)),
                  let expected = scheduled[weekday] else { continue }
            let finished = Set(days[date, default: []].map(\.trackerID))
            if expected.isSubset(of: finished) {
                perfect += 1
            }
        }
        bestStreak = longest
        perfectDays = perfect
    }
}
