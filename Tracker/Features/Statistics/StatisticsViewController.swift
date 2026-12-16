//
//  StatisticsViewController.swift
//  Tracker
//
//  Created by Капитонов Константин on 03.11.2026.
//

import UIKit

final class StatisticsViewController: UIViewController {
    private let titleLabel = UILabel()
    private let scrollView = UIScrollView()
    private let emptyState = UIStackView()
    private let emptyImage = UIImageView(image: .statisticsEmpty)
    private let messageLabel = UILabel()

    private let streakCard = StatisticsCardView(title: NSLocalizedString("statistics.best_streak", comment: "Лучшая серия дней"))
    private let perfectCard = StatisticsCardView(title: NSLocalizedString("statistics.perfect_days", comment: "Идеальные дни"))
    private let completedCard = StatisticsCardView(title: NSLocalizedString("statistics.completed", comment: "Количество выполнений"))
    private let averageCard = StatisticsCardView(title: NSLocalizedString("statistics.average", comment: "Среднее за активный день"))

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        setupTitle()
        setupCards()
        setupEmptyState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshStatistics()
    }

    private func setupTitle() {
        titleLabel.text = NSLocalizedString("statistics.title", comment: "Заголовок статистики")
        titleLabel.font = .systemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = .ypBlack
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 44),
            titleLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16)
        ])
    }

    private func setupEmptyState() {
        emptyImage.contentMode = .scaleAspectFit
        messageLabel.font = .systemFont(ofSize: 12, weight: .medium)
        messageLabel.textColor = .ypBlack
        emptyState.axis = .vertical
        emptyState.alignment = .center
        emptyState.spacing = 8
        emptyState.addArrangedSubview(emptyImage)
        emptyState.addArrangedSubview(messageLabel)
        emptyState.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyState)
        let imageHeight = emptyImage.heightAnchor.constraint(equalToConstant: 80)
        imageHeight.priority = .defaultHigh
        NSLayoutConstraint.activate([
            emptyImage.widthAnchor.constraint(equalToConstant: 80),
            imageHeight,
            emptyState.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            emptyState.centerYAnchor.constraint(equalTo: scrollView.centerYAnchor)
        ])
    }

    private func setupCards() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        let cards = UIStackView(arrangedSubviews: [streakCard, perfectCard, completedCard, averageCard])
        cards.axis = .vertical
        cards.spacing = 12
        cards.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(cards)

        let safeArea = view.safeAreaLayoutGuide
        let content = scrollView.contentLayoutGuide
        let frame = scrollView.frameLayoutGuide
        let preferredHeight = content.heightAnchor.constraint(equalTo: frame.heightAnchor)
        preferredHeight.priority = .defaultLow
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor),
            content.widthAnchor.constraint(equalTo: frame.widthAnchor),
            content.heightAnchor.constraint(greaterThanOrEqualTo: frame.heightAnchor),
            preferredHeight,
            cards.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 16),
            cards.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            cards.topAnchor.constraint(greaterThanOrEqualTo: content.topAnchor, constant: 16),
            cards.centerYAnchor.constraint(equalTo: content.centerYAnchor, constant: -24)
        ])
    }

    private func refreshStatistics() {
        do {
            let records = try TrackerRecordStore().fetchRecords()
            guard !records.isEmpty else {
                showMessage(NSLocalizedString("statistics.empty", comment: "Нет выполнений"), showImage: true)
                return
            }
            let trackers = try TrackerStore().fetchTrackers()
            let statistics = TrackerStatistics(trackers: trackers, records: records)
            streakCard.setValue(statistics.bestStreak)
            perfectCard.setValue(statistics.perfectDays)
            completedCard.setValue(statistics.completed)
            averageCard.setValue(statistics.dailyAverage)
            emptyState.isHidden = true
            scrollView.isHidden = false
        } catch {
            NSLog("Не удалось загрузить статистику: %@", String(describing: error))
            showMessage(NSLocalizedString("statistics.error", comment: "Ошибка загрузки статистики"), showImage: false)
        }
    }

    private func showMessage(_ text: String, showImage: Bool) {
        messageLabel.text = text
        emptyImage.isHidden = !showImage
        emptyState.isHidden = false
        scrollView.isHidden = true
    }
}
