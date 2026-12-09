//
//  StoreSupport.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import CoreData
import UIKit

enum StoreSupport {
	static var context: NSManagedObjectContext { CoreDataStack.shared.context }

	static func fetch(_ entity: String, predicate: NSPredicate? = nil) throws -> [NSManagedObject] {
		let request = NSFetchRequest<NSManagedObject>(entityName: entity)
		request.predicate = predicate
		return try context.fetch(request)
	}

	static func category(named name: String) throws -> NSManagedObject? {
		try fetch("TrackerCategoryCoreData", predicate: NSPredicate(format: "name == %@", name)).first
	}

	static func tracker(id: UUID) throws -> NSManagedObject? {
		try fetch("TrackerCoreData", predicate: NSPredicate(format: "id == %@", id as NSUUID)).first
	}

	static func trackerModel(_ object: NSManagedObject) throws -> Tracker {
		guard let id = object.value(forKey: "id") as? UUID,
			let name = object.value(forKey: "name") as? String,
			let emoji = object.value(forKey: "emoji") as? String,
			let colorData = object.value(forKey: "color") as? Data,
			let color = try NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: colorData),
			let schedule = object.value(forKey: "schedule") as? NSNumber else {
			throw StoreError.invalidStoredData
		}
		let days = Set(Weekday.allCases.filter { schedule.intValue & (1 << $0.rawValue) != 0 })
		return Tracker(id: id, name: name, color: color, emoji: emoji, schedule: days)
	}

	static func recordModel(_ object: NSManagedObject) throws -> TrackerRecord {
		guard let tracker = object.value(forKey: "tracker") as? NSManagedObject,
			let id = tracker.value(forKey: "id") as? UUID,
			let date = object.value(forKey: "date") as? Date else {
			throw StoreError.invalidStoredData
		}
		return TrackerRecord(trackerID: id, date: date)
	}

	static func save() throws {
		do {
			try CoreDataStack.shared.saveContext()
		} catch {
			context.rollback()
			throw error
		}
	}
}
