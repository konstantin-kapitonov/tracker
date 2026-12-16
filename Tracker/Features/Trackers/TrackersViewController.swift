//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Капитонов Константин on 03.11.2026.
//

import UIKit

final class TrackersViewController: UIViewController {
    // MARK: - Constants

    private enum Constants {
        static let addButtonSize: CGFloat = 42
        static let titleFontSize: CGFloat = 34
        static let titleLeadingInset: CGFloat = 16
        static let titleTopInset: CGFloat = 1
        static let searchIconLeadingInset: CGFloat = 8
        static let searchIconSize: CGFloat = 16
        static let searchIconContainerWidth: CGFloat = 30
        static let searchHeight: CGFloat = 36
        static let searchFontSize: CGFloat = 17
        static let searchCornerRadius: CGFloat = 10
        static let searchTrailingInset: CGFloat = 16
        static let searchSpacing: CGFloat = 6
        static let searchTopInset: CGFloat = 7
        static let emptyLabelFontSize: CGFloat = 12
        static let emptyStateSpacing: CGFloat = 8
        static let emptyImageSize: CGFloat = 80
        static let collectionTopInset: CGFloat = 12
        static let collectionHorizontalInset: CGFloat = 16
        static let collectionColumnCount: CGFloat = 2
        static let collectionItemSpacing: CGFloat = 9
        static let collectionLineSpacing: CGFloat = 16
        static let collectionItemHeight: CGFloat = 132
        static let filterButtonHeight: CGFloat = 50
        static let filterButtonInset: CGFloat = 16
        static let collectionHeaderHeight: CGFloat = 48
    }

    // MARK: - Properties

	private let addButton = UIButton(type: .system)
    private let filterButton = UIButton(type: .system)
    private var selectedFilter: TrackerFilter
    private var completedIDs: Set<UUID> = []
    private let datePicker = UIDatePicker()
    private let titleLabel = UILabel()
    private let searchField = UISearchTextField()
    private let cancelSearchButton = UIButton(type: .system)
    private let emptyImageView = UIImageView()
    private let emptyLabel = UILabel()
	
	private var categories: [TrackerCategory] = []
	private var completedTrackers: [TrackerRecord] = []
    private var trackerStore: TrackerStore?
    private var categoryStore: TrackerCategoryStore?
    private var recordStore: TrackerRecordStore?
    private var currentDate: Date
    private var visibleCategories: [TrackerCategory] = []
    private let defaultCategoryName = NSLocalizedString("habit.default_category", comment: "Категория новых привычек")
    private var emptyState: UIStackView!
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())

    enum DataSource {
        case persistent
        case fixed(categories: [TrackerCategory], records: [TrackerRecord])
    }

    private let dataSource: DataSource

    // MARK: - Lifecycle

    init(date: Date = Date(), filter: TrackerFilter = UserDefaultsService.shared.trackerFilter,
         dataSource: DataSource = .persistent) {
        self.currentDate = date
        self.selectedFilter = filter
        self.dataSource = dataSource
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupNavigation()
        setupTitle()
        setupSearch()
        setupCollectionView()
        setupEmptyState()
        setupFilterButton()
        switch dataSource {
        case .persistent:
            setupStores()
        case .fixed(let categories, let records):
            self.categories = categories
            completedTrackers = records
        }
        updateVisibleTrackers()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsService.report(.open)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AnalyticsService.report(.close)
    }

    // MARK: - Setup

    private func setupView() {
		view.backgroundColor = UIColor.ypWhite
    }

    private func setupNavigation() {
        addButton.setImage(UIImage.addTracker.withRenderingMode(.alwaysTemplate), for: .normal)
		addButton.tintColor = .ypBlack
        addButton.addTarget(self, action: #selector(showNewHabit), for: .touchUpInside)
        addButton.translatesAutoresizingMaskIntoConstraints = false

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.date = currentDate
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)

        let addItem = UIBarButtonItem(customView: addButton)
        let dateItem = UIBarButtonItem(customView: datePicker)
        if #available(iOS 26.0, *) {
            addItem.hidesSharedBackground = true
            dateItem.hidesSharedBackground = true
        }
        navigationItem.leftBarButtonItem = addItem
        navigationItem.rightBarButtonItem = dateItem

        NSLayoutConstraint.activate([
            addButton.widthAnchor.constraint(equalToConstant: Constants.addButtonSize),
            addButton.heightAnchor.constraint(equalToConstant: Constants.addButtonSize)
        ])
    }

    private func setupTitle() {
        titleLabel.text = NSLocalizedString("trackers.title", comment: "Заголовок экрана трекеров")
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .bold)
		titleLabel.textColor = UIColor.ypBlack
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
			titleLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: Constants.titleLeadingInset),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.titleTopInset)
        ])
    }

    private func setupSearch() {
		let searchIcon = UIImageView(image: UIImage.search)
        searchIcon.contentMode = .center
        searchIcon.frame = CGRect(x: Constants.searchIconLeadingInset, y: 0, width: Constants.searchIconSize, height: Constants.searchHeight)
        let searchIconContainer = UIView(frame: CGRect(x: 0, y: 0, width: Constants.searchIconContainerWidth, height: Constants.searchHeight))
        searchIconContainer.addSubview(searchIcon)

        searchField.placeholder = NSLocalizedString("trackers.search", comment: "Подсказка поля поиска")
        searchField.font = .systemFont(ofSize: Constants.searchFontSize, weight: .regular)
		searchField.textColor = UIColor.ypBlack
		searchField.backgroundColor = UIColor.ypBackground
        searchField.layer.cornerRadius = Constants.searchCornerRadius
        searchField.leftView = searchIconContainer
		searchField.leftViewMode = .always
        searchField.clearButtonMode = .whileEditing
        searchField.returnKeyType = .search
        searchField.addTarget(self, action: #selector(updateVisibleTrackers), for: .editingChanged)
        searchField.addTarget(self, action: #selector(finishSearch), for: .editingDidEndOnExit)
        searchField.addTarget(self, action: #selector(updateCancelButton), for: [.editingDidBegin, .editingDidEnd])

        cancelSearchButton.setTitle(NSLocalizedString("trackers.cancel_search", comment: "Отмена поиска"), for: .normal)
        cancelSearchButton.titleLabel?.font = .systemFont(ofSize: Constants.searchFontSize)
        cancelSearchButton.tintColor = .ypBlue
        cancelSearchButton.setContentHuggingPriority(.required, for: .horizontal)
        cancelSearchButton.setContentCompressionResistancePriority(UILayoutPriority(999), for: .horizontal)
        cancelSearchButton.addTarget(self, action: #selector(cancelSearch), for: .touchUpInside)
        cancelSearchButton.isHidden = true

        let searchRow = UIStackView(arrangedSubviews: [searchField, cancelSearchButton])
        searchRow.spacing = Constants.searchSpacing
        searchRow.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchRow)

        NSLayoutConstraint.activate([
            searchRow.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            searchRow.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -Constants.searchTrailingInset),
            searchRow.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.searchTopInset),
            searchField.heightAnchor.constraint(equalToConstant: Constants.searchHeight)
        ])
    }

    private func setupEmptyState() {
        emptyImageView.contentMode = .scaleAspectFit
        emptyImageView.translatesAutoresizingMaskIntoConstraints = false

        emptyLabel.font = .systemFont(ofSize: Constants.emptyLabelFontSize, weight: .medium)
        emptyLabel.textColor = UIColor.ypBlack
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false

        let stackView = UIStackView(arrangedSubviews: [emptyImageView, emptyLabel])
        emptyState = stackView
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = Constants.emptyStateSpacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            emptyImageView.widthAnchor.constraint(equalToConstant: Constants.emptyImageSize),
            emptyImageView.heightAnchor.constraint(equalToConstant: Constants.emptyImageSize),
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor)
        ])
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.keyboardDismissMode = .onDrag
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.reuseIdentifier)
        collectionView.register(TrackerCategoryHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: TrackerCategoryHeader.reuseIdentifier)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: Constants.collectionTopInset),
            collectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: Constants.collectionHorizontalInset),
            collectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -Constants.collectionHorizontalInset),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func setupFilterButton() {
        filterButton.setTitle(NSLocalizedString("filters.title", comment: "Кнопка фильтров"), for: .normal)
        filterButton.titleLabel?.font = .systemFont(ofSize: 17)
        filterButton.setTitleColor(.white, for: .normal)
        filterButton.backgroundColor = .ypBlue
        filterButton.layer.cornerRadius = 16
        filterButton.addTarget(self, action: #selector(showFilters), for: .touchUpInside)
        filterButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterButton)
        NSLayoutConstraint.activate([
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.filterButtonInset),
            filterButton.widthAnchor.constraint(equalToConstant: 114),
            filterButton.heightAnchor.constraint(equalToConstant: Constants.filterButtonHeight)
        ])
        collectionView.contentInset.bottom = Constants.filterButtonHeight + 2 * Constants.filterButtonInset
    }

    // MARK: - Actions and tracker state

    private func setupStores() {
        do {
            let trackerStore = try TrackerStore()
            let categoryStore = try TrackerCategoryStore()
            let recordStore = try TrackerRecordStore()
            try categoryStore.migrateDefaultCategory(from: "Новые привычки", to: defaultCategoryName)
            let savedCategories = try categoryStore.fetchCategories()
            let savedRecords = try recordStore.fetchRecords()
            categories = savedCategories
            completedTrackers = savedRecords
            categoryStore.onChange = { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let categories):
                    self.categories = categories
                    self.updateVisibleTrackers()
                case .failure(let error):
                    NSLog("Не удалось обновить категории: %@", String(describing: error))
                }
            }
            recordStore.onChange = { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let records):
                    self.completedTrackers = records
                    self.updateVisibleTrackers()
                case .failure(let error):
                    NSLog("Не удалось обновить отметки выполнения: %@", String(describing: error))
                }
            }
            self.trackerStore = trackerStore
            self.categoryStore = categoryStore
            self.recordStore = recordStore
        } catch {
            addButton.isEnabled = false
            NSLog("Не удалось загрузить данные: %@", String(describing: error))
        }
    }

    @objc private func showFilters() {
        AnalyticsService.report(.click(.filter))
        view.endEditing(true)
        let controller = FiltersViewController(selectedFilter: selectedFilter) { [weak self] filter in
            self?.applyFilter(filter)
        }
        controller.modalPresentationStyle = .pageSheet
        present(controller, animated: true)
    }

    private func applyFilter(_ filter: TrackerFilter) {
        if filter == .today {
            currentDate = Date()
            datePicker.setDate(currentDate, animated: false)
        }
        selectedFilter = filter.isActive ? filter : .all
        UserDefaultsService.shared.trackerFilter = selectedFilter
        updateVisibleTrackers()
    }

    @objc private func dateChanged() {
        currentDate = datePicker.date
        updateVisibleTrackers()
    }

    @objc private func updateCancelButton() {
        cancelSearchButton.isHidden = !searchField.isEditing && !searchField.hasText
    }

    @objc private func cancelSearch() {
        searchField.text = nil
        finishSearch()
        updateCancelButton()
        updateVisibleTrackers()
    }

    @objc private func finishSearch() {
        searchField.resignFirstResponder()
    }

    @objc private func showNewHabit() {
        AnalyticsService.report(.click(.addTrack))
        showHabitForm()
    }

    private func showHabitForm(editing context: NewHabitViewController.EditingContext? = nil) {
        guard let trackerStore else { return }
        let controller = NewHabitViewController(editingContext: context)
        controller.onSave = { tracker, category in
            if context != nil {
                try trackerStore.updateTracker(tracker, inCategoryNamed: category)
            } else {
                try trackerStore.addTracker(tracker, toCategoryNamed: category)
            }
        }
        let navigation = UINavigationController(rootViewController: controller)
        present(navigation, animated: true)
    }

    @objc private func updateVisibleTrackers() {
        let query = searchField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let result = TrackerFilterResult(
            categories: categories,
            records: completedTrackers,
            date: currentDate,
            filter: selectedFilter,
            query: query
        )
        visibleCategories = result.categories
        completedIDs = result.completedIDs
        filterButton.isHidden = !result.hasTrackersForDay

        if visibleCategories.isEmpty {
            let noMatches = !query.isEmpty || selectedFilter.isActive
            emptyImageView.image = noMatches ? .searchEmpty : .emptyTrackers
            emptyLabel.text = noMatches
                ? NSLocalizedString("trackers.search_empty", comment: "Нет совпадений при поиске")
                : NSLocalizedString("trackers.empty", comment: "Пустой список трекеров")
        }
        emptyState.isHidden = !visibleCategories.isEmpty
        collectionView.isHidden = visibleCategories.isEmpty
        collectionView.reloadData()
    }

    private func toggleCompletion(for tracker: Tracker) {
        AnalyticsService.report(.click(.track))
        let calendar = Calendar.current
        guard calendar.startOfDay(for: currentDate) <= calendar.startOfDay(for: Date()) else { return }
        guard let recordStore else { return }
        do {
            if let index = completedTrackers.firstIndex(where: { $0.trackerID == tracker.id && calendar.isDate($0.date, inSameDayAs: currentDate) }) {
                try recordStore.deleteRecord(completedTrackers[index])
                completedTrackers.remove(at: index)
            } else {
                let record = TrackerRecord(trackerID: tracker.id, date: calendar.startOfDay(for: currentDate))
                try recordStore.addRecord(record)
                completedTrackers.append(record)
            }
            updateVisibleTrackers()
        } catch {
            NSLog("Не удалось изменить отметку выполнения: %@", String(describing: error))
        }
    }

}

// MARK: - Tracker actions

private extension TrackersViewController {
    func menu(for tracker: Tracker) -> UIMenu {
        let edit = UIAction(title: NSLocalizedString("tracker.edit", comment: "Редактировать трекер")) { [weak self] _ in
            AnalyticsService.report(.click(.edit))
            self?.editTracker(tracker)
        }
        let delete = UIAction(title: NSLocalizedString("tracker.delete", comment: "Удалить трекер"), attributes: .destructive) { [weak self] _ in
            AnalyticsService.report(.click(.delete))
            self?.confirmDeletion(of: tracker)
        }
        return UIMenu(children: [edit, delete])
    }

    func editTracker(_ tracker: Tracker) {
        guard let category = categories.first(where: { $0.trackers.contains { $0.id == tracker.id } }) else { return }
        let count = completedTrackers.filter { $0.trackerID == tracker.id }.count
        showHabitForm(editing: .init(tracker: tracker, category: category.name, completedDays: count))
    }

    func confirmDeletion(of tracker: Tracker) {
        let message = NSLocalizedString("tracker.delete_confirmation", comment: "Подтверждение удаления трекера")
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .actionSheet)
        let deleteTitle = NSLocalizedString("tracker.delete", comment: "Удалить трекер")
        alert.addAction(UIAlertAction(title: deleteTitle, style: .destructive) { [weak self] _ in
            self?.deleteTracker(tracker)
        })
        alert.addAction(UIAlertAction(title: NSLocalizedString("habit.cancel", comment: "Отменить"), style: .cancel))
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            popover.permittedArrowDirections = []
        }
        present(alert, animated: true)
    }

    func deleteTracker(_ tracker: Tracker) {
        guard let trackerStore else { return }
        do {
            try trackerStore.deleteTracker(id: tracker.id)
        } catch {
            let title = NSLocalizedString("tracker.error", comment: "Ошибка сохранения")
            let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

// MARK: - UICollectionViewDataSource and UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func numberOfSections(in collectionView: UICollectionView) -> Int { visibleCategories.count }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { visibleCategories[section].trackers.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TrackerCell.reuseIdentifier, for: indexPath) as! TrackerCell
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        let records = completedTrackers.filter { $0.trackerID == tracker.id }
        let completed = completedIDs.contains(tracker.id)
        let canComplete = Calendar.current.startOfDay(for: currentDate) <= Calendar.current.startOfDay(for: Date())
        cell.configure(tracker: tracker, count: records.count, completed: completed, canComplete: canComplete)
        cell.menuProvider = { [weak self] in self?.menu(for: tracker) }
        cell.onCompletionTap = { [weak self] in self?.toggleCompletion(for: tracker) }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: TrackerCategoryHeader.reuseIdentifier, for: indexPath) as! TrackerCategoryHeader
        header.configure(title: visibleCategories[indexPath.section].name)
        return header
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: floor((collectionView.bounds.width - Constants.collectionItemSpacing) / Constants.collectionColumnCount), height: Constants.collectionItemHeight)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat { Constants.collectionItemSpacing }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat { Constants.collectionLineSpacing }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize { CGSize(width: collectionView.bounds.width, height: Constants.collectionHeaderHeight) }
}
