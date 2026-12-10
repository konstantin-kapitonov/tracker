//
//  NewCategoryViewController.swift
//  Tracker
//
//  Created by Капитонов Константин on 10.12.2026.
//

import UIKit

final class NewCategoryViewController: UIViewController {
    var onSave: ((String) throws -> Void)?
    private let initialName: String?

    init(initialName: String? = nil) {
        self.initialName = initialName
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private let nameField: UITextField = {
        let field = UITextField()
        field.placeholder = NSLocalizedString("category.placeholder", comment: "Название категории")
        field.backgroundColor = .ypBackground
        field.textColor = .ypBlack
        field.layer.cornerRadius = 16
        field.clearButtonMode = .whileEditing
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 75))
        field.leftViewMode = .always
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("schedule.done", comment: "Готово"), for: .normal)
        button.setTitleColor(.ypWhite, for: .normal)
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        title = initialName == nil
            ? NSLocalizedString("category.new", comment: "Новая категория")
            : NSLocalizedString("category.edit_title", comment: "Редактирование категории")
        nameField.text = initialName
        nameField.delegate = self
        nameField.returnKeyType = .go
        view.backgroundColor = .ypWhite
        nameField.addTarget(self, action: #selector(nameChanged), for: .editingChanged)
        doneButton.addTarget(self, action: #selector(done), for: .touchUpInside)
        view.addSubview(nameField)
        view.addSubview(doneButton)
        NSLayoutConstraint.activate([
            nameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nameField.heightAnchor.constraint(equalToConstant: 75),
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
        nameChanged()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if initialName != nil { nameField.becomeFirstResponder() }
    }

    @objc private func nameChanged() {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        doneButton.isEnabled = !name.isEmpty
        doneButton.backgroundColor = doneButton.isEnabled ? .ypBlack : .ypGray
    }

    @objc private func done() {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, let onSave else { return }
        do {
            try onSave(name)
            navigationController?.popViewController(animated: true)
        } catch {
            let message = (error as? StoreError) == .duplicateCategory
                ? NSLocalizedString("category.duplicate", comment: "Категория уже существует")
                : NSLocalizedString("category.error", comment: "Ошибка категории")
            let alert = UIAlertController(title: message, message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

extension NewCategoryViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
