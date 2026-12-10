//
//  TrackerRecordStore.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import CoreData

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
		try observer.objects.map { object in
			try StoreSupport.recordModel(object)
		}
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
