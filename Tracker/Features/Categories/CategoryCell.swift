//
//  CategoryCell.swift
//  Tracker
//
//  Created by Капитонов Константин on 10.12.2026.
//

import UIKit

final class CategoryCell: UITableViewCell {
    static let reuseIdentifier = "CategoryCell"

    func configure(with row: CategoryViewModel.Row) {
        var content = defaultContentConfiguration()
        content.text = row.title
        content.textProperties.color = .ypBlack
        contentConfiguration = content
        backgroundColor = .ypBackground
        selectionStyle = .none
        accessoryType = row.isSelected ? .checkmark : .none
        tintColor = .ypBlue
        accessibilityTraits = row.isSelected ? [.button, .selected] : .button
    }
}
