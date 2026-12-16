//
//  TrackerCategoryStore.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import CoreData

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
			let trackerModels = try objects.map { tracker in
				try StoreSupport.trackerModel(tracker)
			}
			return TrackerCategory(name: name, trackers: trackerModels)
		}
	}

	func addCategory(named name: String) throws {
		guard try StoreSupport.category(named: name) == nil else { throw StoreError.duplicateCategory }
		let object = NSEntityDescription.insertNewObject(forEntityName: "TrackerCategoryCoreData", into: StoreSupport.context)
		object.setValue(name, forKey: "name")
		try StoreSupport.save()
	}

	func renameCategory(from oldName: String, to newName: String) throws {
		guard let object = try StoreSupport.category(named: oldName) else { throw StoreError.categoryNotFound }
		guard oldName != newName else { return }
		guard try StoreSupport.category(named: newName) == nil else { throw StoreError.duplicateCategory }
		object.setValue(newName, forKey: "name")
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
