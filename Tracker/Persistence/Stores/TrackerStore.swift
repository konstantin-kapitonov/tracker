//
//  TrackerStore.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import CoreData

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
		try observer.objects.map { object in
			try StoreSupport.trackerModel(object)
		}
	}

	func addTracker(_ tracker: Tracker, toCategoryNamed categoryName: String) throws {
		guard let category = try StoreSupport.category(named: categoryName) else { throw StoreError.categoryNotFound }
		guard try StoreSupport.tracker(id: tracker.id) == nil else { throw StoreError.duplicateTracker }
		let color = try NSKeyedArchiver.archivedData(withRootObject: tracker.color, requiringSecureCoding: true)
		let object = NSEntityDescription.insertNewObject(forEntityName: "TrackerCoreData", into: StoreSupport.context)
		object.setValue(tracker.id, forKey: "id")
		updateFields(of: object, from: tracker, color: color)
		category.mutableOrderedSetValue(forKey: "trackers").add(object)
		try StoreSupport.save()
	}

	func updateTracker(_ tracker: Tracker, inCategoryNamed categoryName: String) throws {
		guard let object = try StoreSupport.tracker(id: tracker.id) else { throw StoreError.trackerNotFound }
		guard let category = try StoreSupport.category(named: categoryName) else { throw StoreError.categoryNotFound }
		let color = try NSKeyedArchiver.archivedData(withRootObject: tracker.color, requiringSecureCoding: true)
		updateFields(of: object, from: tracker, color: color)
		if (object.value(forKey: "category") as? NSManagedObject) !== category {
			category.mutableOrderedSetValue(forKey: "trackers").add(object)
		}
		try StoreSupport.save()
	}

	private func updateFields(of object: NSManagedObject, from tracker: Tracker, color: Data) {
		object.setValue(tracker.name, forKey: "name")
		object.setValue(color, forKey: "color")
		object.setValue(tracker.emoji, forKey: "emoji")
		object.setValue(tracker.schedule.reduce(0) { $0 | (1 << $1.rawValue) }, forKey: "schedule")
	}

	func deleteTracker(id: UUID) throws {
		guard let object = try StoreSupport.tracker(id: id) else { throw StoreError.trackerNotFound }
		StoreSupport.context.delete(object)
		try StoreSupport.save()
	}
}
