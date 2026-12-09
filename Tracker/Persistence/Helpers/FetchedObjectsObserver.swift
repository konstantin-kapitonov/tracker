//
//  FetchedObjectsObserver.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import CoreData

final class FetchedObjectsObserver: NSObject, NSFetchedResultsControllerDelegate {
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
