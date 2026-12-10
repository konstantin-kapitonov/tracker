//
//  Tracker.swift
//  Tracker
//
//  Created by Капитонов Константин on 01.11.2026.
//

import UIKit

// Значения совпадают с Calendar.Component.weekday: воскресенье — 1, суббота — 7.
enum Weekday: Int, CaseIterable, Hashable {
	case monday = 2
	case tuesday = 3
	case wednesday = 4
	case thursday = 5
	case friday = 6
	case saturday = 7
	case sunday = 1

	var fullName: String {
		switch self {
		case .monday: return NSLocalizedString("weekday.monday", comment: "Понедельник")
		case .tuesday: return NSLocalizedString("weekday.tuesday", comment: "Вторник")
		case .wednesday: return NSLocalizedString("weekday.wednesday", comment: "Среда")
		case .thursday: return NSLocalizedString("weekday.thursday", comment: "Четверг")
		case .friday: return NSLocalizedString("weekday.friday", comment: "Пятница")
		case .saturday: return NSLocalizedString("weekday.saturday", comment: "Суббота")
		case .sunday: return NSLocalizedString("weekday.sunday", comment: "Воскресенье")
		}
	}

	var shortName: String {
		switch self {
		case .monday: return NSLocalizedString("weekday.short.monday", comment: "Пн")
		case .tuesday: return NSLocalizedString("weekday.short.tuesday", comment: "Вт")
		case .wednesday: return NSLocalizedString("weekday.short.wednesday", comment: "Ср")
		case .thursday: return NSLocalizedString("weekday.short.thursday", comment: "Чт")
		case .friday: return NSLocalizedString("weekday.short.friday", comment: "Пт")
		case .saturday: return NSLocalizedString("weekday.short.saturday", comment: "Сб")
		case .sunday: return NSLocalizedString("weekday.short.sunday", comment: "Вс")
		}
	}
}

struct Tracker: Hashable {
	let id: UUID
	let name: String
	let color: UIColor
	let emoji: String
	let schedule: Set<Weekday>
}
