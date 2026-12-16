//
//  StatisticsCardView.swift
//  Tracker
//
//  Created by Капитонов Константин on 16.12.2026.
//

import UIKit

final class StatisticsCardView: UIView {
    private let gradient = CAGradientLayer()

    private let valueLabel = UILabel()
    private let border = CAShapeLayer()

    init(title: String) {
        super.init(frame: .zero)
        isAccessibilityElement = true
        accessibilityLabel = title
        setupBorder()

        valueLabel.font = .systemFont(ofSize: 34, weight: .bold)
        valueLabel.textColor = .ypBlack
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .ypBlack

        let labels = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        labels.axis = .vertical
        labels.distribution = .equalSpacing
        labels.translatesAutoresizingMaskIntoConstraints = false
        addSubview(labels)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 90),
            labels.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            labels.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            labels.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            labels.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func setValue(_ value: Int) {
        let text = value.formatted()
        valueLabel.text = text
        accessibilityValue = text
    }

    private func setupBorder() {
        layer.insertSublayer(gradient, at: 0)
        gradient.colors = [
            UIColor.colorSelection1.cgColor,
            UIColor.colorSelection9.cgColor,
            UIColor.colorSelection3.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        border.fillColor = nil
        border.strokeColor = UIColor.black.cgColor
        border.lineWidth = 1
        gradient.mask = border
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
        border.frame = bounds
        border.path = UIBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 16).cgPath
    }
}
