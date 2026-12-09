//
//  CoreDataStack.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import CoreData

final class CoreDataStack {
	static let shared = CoreDataStack()

	let persistentContainer: NSPersistentContainer

	var context: NSManagedObjectContext {
		persistentContainer.viewContext
	}

	private init() {
		persistentContainer = NSPersistentContainer(name: "TrackerModel")
		persistentContainer.loadPersistentStores { _, error in
			if let error = error {
				fatalError("Failed to load the Core Data store: \(error)")
			}
		}
	}

	func saveContext() throws {
		guard context.hasChanges else { return }
		try context.save()
	}
}
