//
//  StoreChangeNotifier.swift
//  Tracker
//
//  Created by Капитонов Константин on 09.12.2026.
//

import Foundation

// Контроллеры используют основной контекст; уведомления объединяются до следующего
// прохода главного цикла, когда все связанные объекты уже обновлены.
final class StoreChangeNotifier {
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
