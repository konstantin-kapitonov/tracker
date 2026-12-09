//
//  StoreError.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

enum StoreError: Error {
	case categoryNotFound
	case trackerNotFound
	case recordNotFound
	case duplicateCategory
	case duplicateTracker
	case duplicateRecord
	case invalidStoredData
}
