//
//  Store.swift
//  Tracker
//

import CoreData
import UIKit

enum StoreError: Error {
	case categoryNotFound
	case trackerNotFound
	case recordNotFound
	case duplicateCategory
	case duplicateTracker
	case duplicateRecord
	case invalidStoredData
}

private enum StoreSupport {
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

// Контроллеры используют основной контекст; уведомления объединяются до следующего
// прохода главного цикла, когда все связанные объекты уже обновлены.
private final class StoreChangeNotifier {
	var onChange: (() -> Void)?
	private var isScheduled = false

	func schedule() {
		guard !isScheduled else { return }
		isScheduled = true
		DispatchQueue.main.async { [weak self] in
			guard let self else { return }
			self.isScheduled = false
			self.onChange?()
		}
	}
}

private final class FetchedObjectsObserver: NSObject, NSFetchedResultsControllerDelegate {
	private let controller: NSFetchedResultsController<NSManagedObject>
	var onChange: (() -> Void)?

	var objects: [NSManagedObject] { controller.fetchedObjects ?? [] }

	init(entity: String, sortKey: String) throws {
		let request = NSFetchRequest<NSManagedObject>(entityName: entity)
		request.sortDescriptors = [NSSortDescriptor(key: sortKey, ascending: true)]
		controller = NSFetchedResultsController(
			fetchRequest: request,
			managedObjectContext: StoreSupport.context,
			sectionNameKeyPath: nil,
			cacheName: nil
		)
		super.init()
		controller.delegate = self
		try controller.performFetch()
	}

	func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
		onChange?()
	}
}

final class TrackerStore {
	private let observer: FetchedObjectsObserver
	private let notifier = StoreChangeNotifier()

	// Результат содержит актуальный снимок или ошибку преобразования данных.
	var onChange: ((Result<[Tracker], Error>) -> Void)?

	init() throws {
		observer = try FetchedObjectsObserver(entity: "TrackerCoreData", sortKey: "name")
		observer.onChange = { [weak notifier] in notifier?.schedule() }
		notifier.onChange = { [weak self] in
			guard let self else { return }
			self.onChange?(Result { try self.fetchTrackers() })
		}
	}

	func fetchTrackers() throws -> [Tracker] {
		try observer.objects.map(StoreSupport.trackerModel)
	}

	func addTracker(_ tracker: Tracker, toCategoryNamed categoryName: String) throws {
		guard let category = try StoreSupport.category(named: categoryName) else { throw StoreError.categoryNotFound }
		guard try StoreSupport.tracker(id: tracker.id) == nil else { throw StoreError.duplicateTracker }
		let color = try NSKeyedArchiver.archivedData(withRootObject: tracker.color, requiringSecureCoding: true)
		let object = NSEntityDescription.insertNewObject(forEntityName: "TrackerCoreData", into: StoreSupport.context)
		object.setValue(tracker.id, forKey: "id")
		object.setValue(tracker.name, forKey: "name")
		object.setValue(color, forKey: "color")
		object.setValue(tracker.emoji, forKey: "emoji")
		object.setValue(tracker.schedule.reduce(0) { $0 | (1 << $1.rawValue) }, forKey: "schedule")
		category.mutableOrderedSetValue(forKey: "trackers").add(object)
		try StoreSupport.save()
	}

	func deleteTracker(id: UUID) throws {
		guard let object = try StoreSupport.tracker(id: id) else { throw StoreError.trackerNotFound }
		StoreSupport.context.delete(object)
		try StoreSupport.save()
	}
}

final class TrackerCategoryStore {
	private let observer: FetchedObjectsObserver
	private let trackerObserver: FetchedObjectsObserver
	private let notifier = StoreChangeNotifier()
	var onChange: ((Result<[TrackerCategory], Error>) -> Void)?

	init() throws {
		observer = try FetchedObjectsObserver(entity: "TrackerCategoryCoreData", sortKey: "name")
		// Снимок категории включает поля трекеров, поэтому отслеживаем и их изменения.
		trackerObserver = try FetchedObjectsObserver(entity: "TrackerCoreData", sortKey: "name")
		observer.onChange = { [weak notifier] in notifier?.schedule() }
		trackerObserver.onChange = { [weak notifier] in notifier?.schedule() }
		notifier.onChange = { [weak self] in
			guard let self else { return }
			self.onChange?(Result { try self.fetchCategories() })
		}
	}

	func fetchCategories() throws -> [TrackerCategory] {
		try observer.objects.map { object in
			guard let name = object.value(forKey: "name") as? String,
				let trackers = object.value(forKey: "trackers") as? NSOrderedSet,
				let objects = trackers.array as? [NSManagedObject] else {
				throw StoreError.invalidStoredData
			}
			return TrackerCategory(name: name, trackers: try objects.map(StoreSupport.trackerModel))
		}
	}

	func addCategory(named name: String) throws {
		guard try StoreSupport.category(named: name) == nil else { throw StoreError.duplicateCategory }
		let object = NSEntityDescription.insertNewObject(forEntityName: "TrackerCategoryCoreData", into: StoreSupport.context)
		object.setValue(name, forKey: "name")
		try StoreSupport.save()
	}

	func migrateDefaultCategory(from oldName: String, to newName: String) throws {
		guard oldName != newName, let oldCategory = try StoreSupport.category(named: oldName) else { return }
		if let newCategory = try StoreSupport.category(named: newName) {
			let oldTrackers = oldCategory.mutableOrderedSetValue(forKey: "trackers").array
			let newTrackers = newCategory.mutableOrderedSetValue(forKey: "trackers")
			for tracker in oldTrackers {
				newTrackers.add(tracker)
			}
			StoreSupport.context.delete(oldCategory)
		} else {
			oldCategory.setValue(newName, forKey: "name")
		}
		try StoreSupport.save()
		StoreSupport.context.processPendingChanges()
	}

	func deleteCategory(named name: String) throws {
		guard let object = try StoreSupport.category(named: name) else { throw StoreError.categoryNotFound }
		StoreSupport.context.delete(object)
		try StoreSupport.save()
	}
}

final class TrackerRecordStore {
	private let observer: FetchedObjectsObserver
	private let notifier = StoreChangeNotifier()
	var onChange: ((Result<[TrackerRecord], Error>) -> Void)?

	init() throws {
		observer = try FetchedObjectsObserver(entity: "TrackerRecordCoreData", sortKey: "date")
		observer.onChange = { [weak notifier] in notifier?.schedule() }
		notifier.onChange = { [weak self] in
			guard let self else { return }
			self.onChange?(Result { try self.fetchRecords() })
		}
	}

	func fetchRecords() throws -> [TrackerRecord] {
		try observer.objects.map(StoreSupport.recordModel)
	}

	func addRecord(_ record: TrackerRecord) throws {
		guard let tracker = try StoreSupport.tracker(id: record.trackerID) else { throw StoreError.trackerNotFound }
		guard try findRecord(record) == nil else { throw StoreError.duplicateRecord }
		let object = NSEntityDescription.insertNewObject(forEntityName: "TrackerRecordCoreData", into: StoreSupport.context)
		object.setValue(tracker, forKey: "tracker")
		object.setValue(record.date, forKey: "date")
		try StoreSupport.save()
	}

	func deleteRecord(_ record: TrackerRecord) throws {
		guard let object = try findRecord(record) else { throw StoreError.recordNotFound }
		StoreSupport.context.delete(object)
		try StoreSupport.save()
	}

	private func findRecord(_ record: TrackerRecord) throws -> NSManagedObject? {
		let predicate = NSPredicate(format: "tracker.id == %@ AND date == %@", record.trackerID as NSUUID, record.date as NSDate)
		return try StoreSupport.fetch("TrackerRecordCoreData", predicate: predicate).first
	}
}
