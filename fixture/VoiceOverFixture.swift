import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = FixtureViewController()
        self.window = window
        window.makeKeyAndVisible()
    }
}

final class FocusButton: UIButton {
    var onFocus: (() -> Void)?

    override func accessibilityElementDidBecomeFocused() {
        super.accessibilityElementDidBecomeFocused()
        onFocus?()
    }
}

final class PageBoundaryLabel: UILabel {
    var onFocus: (() -> Void)?

    override func accessibilityElementDidBecomeFocused() {
        super.accessibilityElementDidBecomeFocused()
        onFocus?()
    }
}

final class FixtureViewController: UIViewController {
    private let first = FocusButton(type: .system)
    private let second = FocusButton(type: .system)
    private let pageTwoStart = FocusButton(type: .system)
    private let boundary = PageBoundaryLabel()
    private let firstPage = UIStackView()
    private let secondPage = UIStackView()

    private let pageLabel = UILabel()
    private let focusLabel = UILabel()
    private let activationLabel = UILabel()
    private var page = 1
    private var focusCount = 0
    private var activationCount = 0
    private var postedInitialFocus = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        configure(first, title: "First stop")
        configure(second, title: "Second stop")
        configure(pageTwoStart, title: "Page two start")

        boundary.text = "End of page one"
        boundary.font = .preferredFont(forTextStyle: .body)
        boundary.textAlignment = .center
        boundary.isAccessibilityElement = true
        boundary.onFocus = { [weak self] in
            self?.recordFocus("End of page one")
            DispatchQueue.main.async { [weak self] in
                self?.turnPageAtBoundary()
            }
        }

        firstPage.axis = .vertical
        firstPage.spacing = 12
        [first, second, boundary].forEach(firstPage.addArrangedSubview)
        secondPage.axis = .vertical
        secondPage.addArrangedSubview(pageTwoStart)
        secondPage.isHidden = true

        configure(pageLabel, text: "Page 1 of 2")
        pageLabel.font = .preferredFont(forTextStyle: .title1)
        configure(focusLabel, text: "Focus 0: none")
        configure(activationLabel, text: "Activations 0: none")

        let status = UIStackView(arrangedSubviews: [focusLabel, activationLabel])
        status.axis = .vertical
        status.spacing = 8
        status.accessibilityElementsHidden = true

        let stack = UIStackView(arrangedSubviews: [pageLabel, firstPage, secondPage, status])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])

        view.accessibilityElements = [first, second, boundary]
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !postedInitialFocus else { return }

        postedInitialFocus = true
        DispatchQueue.main.async { [weak self] in
            guard let self, UIAccessibility.isVoiceOverRunning else { return }
            UIAccessibility.post(notification: .screenChanged, argument: self.first)
        }
    }

    private func configure(_ button: FocusButton, title: String) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.buttonSize = .large
        button.configuration = configuration
        button.accessibilityLabel = title
        button.addTarget(self, action: #selector(activateStop(_:)), for: .touchUpInside)
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
        button.onFocus = { [weak self] in
            self?.recordFocus(title)
        }
    }

    private func configure(_ label: UILabel, text: String) {
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 15, weight: .regular)
        label.numberOfLines = 0
        label.isAccessibilityElement = false
    }

    private func recordFocus(_ title: String) {
        focusCount += 1
        let event = "Focus \(focusCount): \(title)"
        focusLabel.text = event
        NSLog("VoiceOver fixture %@", event)
    }

    private func turnPageAtBoundary() {
        guard page == 1, UIAccessibility.isVoiceOverRunning else { return }
        page = 2
        pageLabel.text = "Page 2 of 2"
        firstPage.isHidden = true
        secondPage.isHidden = false
        view.accessibilityElements = [pageTwoStart]
        view.layoutIfNeeded()
        NSLog("VoiceOver fixture Page 2 of 2")
        UIAccessibility.post(notification: .screenChanged, argument: pageTwoStart)
    }

    @objc private func activateStop(_ sender: UIButton) {
        activationCount += 1
        let event = "Activations \(activationCount): \(sender.accessibilityLabel ?? "button")"
        activationLabel.text = event
        NSLog("VoiceOver fixture %@", event)
    }
}
