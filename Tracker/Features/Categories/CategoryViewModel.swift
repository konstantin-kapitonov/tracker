//
//  CategoryViewModel.swift
//  Tracker
//
//  Created by Капитонов Константин on 10.12.2026.
//

import Foundation

final class CategoryViewModel {
    struct Row {
        let title: String
        let isSelected: Bool
    }

    var onChange: (() -> Void)?
    var onError: ((Error) -> Void)?
    var onSelect: ((String) -> Void)?
    var onSelectionChanged: ((String?) -> Void)?

    private let store: TrackerCategoryStore
    private var categories: [TrackerCategory] = []
    private var selectedName: String?

    var numberOfRows: Int { categories.count }
    var isEmpty: Bool { categories.isEmpty }

    init(store: TrackerCategoryStore, selectedName: String?) {
        self.store = store
        self.selectedName = selectedName
        store.onChange = { [weak self] result in
            switch result {
            case .success(let categories):
                self?.categories = categories
                self?.onChange?()
            case .failure(let error):
                self?.onError?(error)
            }
        }
    }

    func loadCategories() {
        do {
            categories = try store.fetchCategories()
            onChange?()
        } catch {
            onError?(error)
        }
    }

    func row(at index: Int) -> Row {
        let name = categories[index].name
        return Row(title: name, isSelected: name == selectedName)
    }

    func selectRow(at index: Int) {
        let name = categories[index].name
        selectedName = name
        onChange?()
        onSelect?(name)
    }

    func renameCategory(from oldName: String, to newName: String) throws {
        try store.renameCategory(from: oldName, to: newName)
        if selectedName == oldName {
            selectedName = newName
            onSelectionChanged?(newName)
        }
        loadCategories()
    }

    func deleteCategory(named name: String) throws {
        try store.deleteCategory(named: name)
        if selectedName == name {
            selectedName = nil
            onSelectionChanged?(nil)
        }
        loadCategories()
    }

    func addCategory(named name: String) throws {
        try store.addCategory(named: name)
    }
}
