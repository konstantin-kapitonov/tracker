//
//  OnboardingViewController.swift
//  Tracker
//
//  Created by Капитонов Константин on 10.12.2026.
//

import UIKit

final class OnboardingViewController: UIViewController {
    static let completedKey = "hasCompletedOnboarding"
    var onFinish: (() -> Void)?

    private let pageController = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal)
    private let pageControl = UIPageControl()
    private lazy var pages: [OnboardingPageViewController] = [
        OnboardingPageViewController(index: 0, imageName: "onboarding_1", message: NSLocalizedString("onboarding.first", comment: "Первая страница онбординга")),
        OnboardingPageViewController(index: 1, imageName: "onboarding_2", message: NSLocalizedString("onboarding.second", comment: "Вторая страница онбординга"))
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupPageController()
        setupControls()
    }

    private func setupPageController() {
        pageController.dataSource = self
        pageController.delegate = self
        addChild(pageController)
        pageController.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pageController.view)
        NSLayoutConstraint.activate([
            pageController.view.topAnchor.constraint(equalTo: view.topAnchor),
            pageController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            pageController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pageController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        pageController.didMove(toParent: self)
        pageController.setViewControllers([pages[0]], direction: .forward, animated: false)
    }

    private func setupControls() {
        pageControl.numberOfPages = pages.count
        pageControl.currentPageIndicatorTintColor = .ypBlack
        pageControl.pageIndicatorTintColor = UIColor.ypBlack.withAlphaComponent(0.3)
        pageControl.isUserInteractionEnabled = false
        pageControl.translatesAutoresizingMaskIntoConstraints = false

        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("onboarding.finish", comment: "Завершить онбординг"), for: .normal)
        button.setTitleColor(.ypWhite, for: .normal)
        button.backgroundColor = .ypBlack
        button.layer.cornerRadius = 16
        button.addTarget(self, action: #selector(finish), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(pageControl)
        view.addSubview(button)
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            button.heightAnchor.constraint(equalToConstant: 60),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -24)
        ])
    }

    @objc private func finish() {
        UserDefaults.standard.set(true, forKey: Self.completedKey)
        onFinish?()
    }
}

extension OnboardingViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let page = viewController as? OnboardingPageViewController, page.index > 0 else { return nil }
        return pages[page.index - 1]
    }

    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let page = viewController as? OnboardingPageViewController, page.index + 1 < pages.count else { return nil }
        return pages[page.index + 1]
    }

    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        guard completed, let page = pageViewController.viewControllers?.first as? OnboardingPageViewController else { return }
        pageControl.currentPage = page.index
    }
}
