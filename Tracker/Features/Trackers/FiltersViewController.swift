//
//  FiltersViewController.swift
//  Tracker
//
//  Created by Капитонов Константин on 16.12.2026.
//

import UIKit

final class FiltersViewController: UIViewController {
    private let selectedFilter: TrackerFilter
    private let onSelect: (TrackerFilter) -> Void
    private let tableView = UITableView()
    private let reuseIdentifier = "FilterCell"

    init(selectedFilter: TrackerFilter, onSelect: @escaping (TrackerFilter) -> Void) {
        self.selectedFilter = selectedFilter
        self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        let titleLabel = UILabel()
        titleLabel.text = NSLocalizedString("filters.title", comment: "Заголовок фильтров")
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .ypBlack
        titleLabel.accessibilityTraits = .header
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: reuseIdentifier)
        tableView.rowHeight = 75
        tableView.layer.cornerRadius = 16
        tableView.backgroundColor = .ypBackground
        tableView.separatorColor = .ypLightGray
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.alwaysBounceVertical = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        let safeArea = view.safeAreaLayoutGuide
        let height = tableView.heightAnchor.constraint(equalToConstant: tableView.rowHeight * CGFloat(TrackerFilter.allCases.count))
        height.priority = .defaultHigh
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 28),
            titleLabel.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            tableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            tableView.bottomAnchor.constraint(lessThanOrEqualTo: safeArea.bottomAnchor, constant: -16),
            height
        ])
    }
}

extension FiltersViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        TrackerFilter.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: reuseIdentifier, for: indexPath)
        let filter = TrackerFilter.allCases[indexPath.row]
        let checked = filter.isActive && filter == selectedFilter
        var content = cell.defaultContentConfiguration()
        content.text = filter.title
        content.textProperties.color = .ypBlack
        cell.contentConfiguration = content
        cell.backgroundColor = .ypBackground
        cell.tintColor = .ypBlue
        cell.accessoryType = checked ? .checkmark : .none
        cell.accessibilityTraits = checked ? [.button, .selected] : .button
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelect(TrackerFilter.allCases[indexPath.row])
        dismiss(animated: true)
    }
}

private extension TrackerFilter {
    var title: String {
        switch self {
        case .all: return NSLocalizedString("filters.all", comment: "Все трекеры")
        case .today: return NSLocalizedString("filters.today", comment: "Трекеры на сегодня")
        case .completed: return NSLocalizedString("filters.completed", comment: "Завершённые трекеры")
        case .incomplete: return NSLocalizedString("filters.incomplete", comment: "Незавершённые трекеры")
        }
    }
}
