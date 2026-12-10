//
//  CategoryViewController.swift
//  Tracker
//
//  Created by Капитонов Константин on 10.12.2026.
//

import UIKit

final class CategoryViewController: UIViewController {
    private enum Constants {
        static let horizontalInset: CGFloat = 16
        static let topInset: CGFloat = 24
        static let bottomInset: CGFloat = 16
        static let rowHeight: CGFloat = 75
        static let buttonHeight: CGFloat = 60
        static let cornerRadius: CGFloat = 16
    }

    var onSelect: ((String) -> Void)?
    var onSelectionChanged: ((String?) -> Void)?
    private let viewModel: CategoryViewModel
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let emptyState = UIStackView()

    init(viewModel: CategoryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        title = NSLocalizedString("habit.category", comment: "Категория трекера")
        view.backgroundColor = .ypWhite
        setupUI()
        viewModel.onChange = { [weak self] in self?.updateState() }
        viewModel.onError = { [weak self] error in self?.showError(error) }
        viewModel.onSelectionChanged = { [weak self] name in self?.onSelectionChanged?(name) }
        viewModel.onSelect = { [weak self] name in
            self?.onSelect?(name)
            self?.navigationController?.popViewController(animated: true)
        }
        viewModel.loadCategories()
    }

    private func setupUI() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)
        tableView.rowHeight = Constants.rowHeight
        tableView.backgroundColor = .clear
        tableView.separatorColor = .ypLightGray
        tableView.separatorInset = UIEdgeInsets(top: 0, left: Constants.horizontalInset, bottom: 0, right: Constants.horizontalInset)
        tableView.layoutMargins = UIEdgeInsets(top: 0, left: Constants.horizontalInset, bottom: 0, right: Constants.horizontalInset)
        tableView.estimatedSectionHeaderHeight = 0
        tableView.estimatedSectionFooterHeight = 0
        tableView.translatesAutoresizingMaskIntoConstraints = false

        let image = UIImageView(image: .emptyTrackers)
        image.contentMode = .scaleAspectFit
        let label = UILabel()
        label.text = NSLocalizedString("category.empty", comment: "Пустой список категорий")
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .ypBlack
        label.textAlignment = .center
        label.numberOfLines = 0
        emptyState.axis = .vertical
        emptyState.spacing = 8
        emptyState.alignment = .center
        emptyState.addArrangedSubview(image)
        emptyState.addArrangedSubview(label)
        emptyState.translatesAutoresizingMaskIntoConstraints = false

        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("category.add", comment: "Добавить категорию"), for: .normal)
        button.setTitleColor(.ypWhite, for: .normal)
        button.backgroundColor = .ypBlack
        button.layer.cornerRadius = Constants.cornerRadius
        button.addTarget(self, action: #selector(addCategory), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        [tableView, emptyState, button].forEach { view.addSubview($0) }
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.bottomInset),
            button.heightAnchor.constraint(equalToConstant: Constants.buttonHeight),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.topInset),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -Constants.topInset),
            emptyState.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyState.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyState.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: Constants.horizontalInset),
            image.widthAnchor.constraint(equalToConstant: 80),
            image.heightAnchor.constraint(equalToConstant: 80)
        ])
    }

    private func updateState() {
        tableView.reloadData()
        tableView.isHidden = viewModel.isEmpty
        emptyState.isHidden = !viewModel.isEmpty
    }

    private func showError(_ error: Error) {
        NSLog("Ошибка категорий: %@", String(describing: error))
        let alert = UIAlertController(title: NSLocalizedString("category.error", comment: "Ошибка категории"), message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func editCategory(named name: String) {
        let controller = NewCategoryViewController(initialName: name)
        controller.onSave = { [weak self] newName in
            try self?.viewModel.renameCategory(from: name, to: newName)
        }
        navigationController?.pushViewController(controller, animated: true)
    }

    private func confirmDeletion(named name: String) {
        let alert = UIAlertController(title: NSLocalizedString("category.delete_confirmation", comment: "Подтверждение удаления категории"), message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: NSLocalizedString("category.delete", comment: "Удалить"), style: .destructive) { [weak self] _ in
            guard let self else { return }
            do {
                try self.viewModel.deleteCategory(named: name)
            } catch {
                self.showError(error)
            }
        })
        alert.addAction(UIAlertAction(title: NSLocalizedString("habit.cancel", comment: "Отменить"), style: .cancel))
        present(alert, animated: true)
    }

    @objc private func addCategory() {
        let controller = NewCategoryViewController()
        controller.onSave = { [weak self] name in
            guard let self else { return }
            try self.viewModel.addCategory(named: name)
        }
        navigationController?.pushViewController(controller, animated: true)
    }
}

extension CategoryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { viewModel.numberOfRows }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CategoryCell.reuseIdentifier, for: indexPath) as! CategoryCell
        cell.configure(with: viewModel.row(at: indexPath.row))
        return cell
    }

    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let name = viewModel.row(at: indexPath.row).title
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let edit = UIAction(title: NSLocalizedString("category.edit", comment: "Редактировать")) { [weak self] _ in
                self?.editCategory(named: name)
            }
            let delete = UIAction(title: NSLocalizedString("category.delete", comment: "Удалить"), attributes: .destructive) { [weak self] _ in
                self?.confirmDeletion(named: name)
            }
            return UIMenu(children: [edit, delete])
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.selectRow(at: indexPath.row)
    }
}
