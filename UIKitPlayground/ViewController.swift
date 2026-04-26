//
//  ViewController.swift
//  UIKitPlayground
//
//  Created by masa on 2026/04/25.
//

import UIKit

class ViewController: UIViewController {
    private let demoCards = ZoomDemoData.makeCards()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        buildMenu()
    }

    private func setupLayout() {
        let titleLabel = UILabel()
        titleLabel.text = "Zoom Transition Playground"
        titleLabel.font = .systemFont(ofSize: 32, weight: .bold)
        titleLabel.numberOfLines = 0

        let descriptionLabel = UILabel()
        descriptionLabel.text = "4つの実装パターンを分けて配置しています。各ボタンから一覧画面を `fullScreen` で起動して挙動確認できます。"
        descriptionLabel.font = .systemFont(ofSize: 16, weight: .medium)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0

        contentStack.axis = .vertical
        contentStack.spacing = 14
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        let headerStack = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel, contentStack])
        headerStack.axis = .vertical
        headerStack.spacing = 18
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(headerStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            headerStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            headerStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            headerStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            headerStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
        ])
    }

    private func buildMenu() {
        let demos: [(title: String, subtitle: String, action: Selector)] = [
            (
                "iOS16+ / UIKitのみ",
                "一覧・詳細とも UIKit。custom zoom transition で実装。",
                #selector(openIOS16UIKitDemo)
            ),
            (
                "iOS17+ / UIKit + SwiftUI混合",
                "遷移は UIKit custom transition。画面描画は SwiftUI。",
                #selector(openIOS17MixedDemo)
            ),
            (
                "iOS18+ / SwiftUIのみ",
                "一覧から詳細まで SwiftUI。zoom は標準 navigation transition。",
                #selector(openIOS18SwiftUIDemo)
            ),
            (
                "iOS18+ / UIKitのみ",
                "一覧・詳細とも UIKit。zoom は `preferredTransition` を使用。",
                #selector(openIOS18UIKitDemo)
            ),
        ]

        demos.forEach { demo in
            contentStack.addArrangedSubview(makeButton(title: demo.title, subtitle: demo.subtitle, action: demo.action))
        }
    }

    private func makeButton(title: String, subtitle: String, action: Selector) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.subtitle = subtitle
        configuration.cornerStyle = .large
        configuration.buttonSize = .large
        configuration.baseBackgroundColor = .secondarySystemBackground
        configuration.baseForegroundColor = .label
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 18, leading: 18, bottom: 18, trailing: 18)
        configuration.titleAlignment = .leading

        let button = UIButton(configuration: configuration)
        button.contentHorizontalAlignment = .leading
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    private func presentEntryViewController(_ viewController: UIViewController) {
        present(viewController, animated: true)
    }

    private func showUnavailableAlert(requiredVersion: String) {
        let alert = UIAlertController(
            title: "Unavailable",
            message: "このデモは \(requiredVersion) 以降で確認できます。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func openIOS16UIKitDemo() {
        presentEntryViewController(IOS16UIKitDemoLauncher.makeEntryViewController(cards: demoCards))
    }

    @objc private func openIOS17MixedDemo() {
        guard #available(iOS 17.0, *) else {
            showUnavailableAlert(requiredVersion: "iOS 17")
            return
        }

        presentEntryViewController(IOS17MixedDemoLauncher.makeEntryViewController(cards: demoCards))
    }

    @objc private func openIOS18SwiftUIDemo() {
        guard #available(iOS 18.0, *) else {
            showUnavailableAlert(requiredVersion: "iOS 18")
            return
        }

        presentEntryViewController(IOS18SwiftUIDemoLauncher.makeEntryViewController(cards: demoCards))
    }

    @objc private func openIOS18UIKitDemo() {
        guard #available(iOS 18.0, *) else {
            showUnavailableAlert(requiredVersion: "iOS 18")
            return
        }

        presentEntryViewController(IOS18UIKitDemoLauncher.makeEntryViewController(cards: demoCards))
    }
}
