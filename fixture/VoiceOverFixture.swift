import UIKit
import UserNotifications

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

final class FixtureViewController: UIViewController {
    private let first = FocusButton(type: .system)
    private let second = FocusButton(type: .system)
    private let third = FocusButton(type: .system)
    private let permission = FocusButton(type: .system)

    private let focusLabel = UILabel()
    private let activationLabel = UILabel()
    private let permissionLabel = UILabel()
    private var focusCount = 0
    private var activationCount = 0
    private var postedInitialFocus = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let heading = UILabel()
        heading.text = "VoiceOver fixture"
        heading.font = .preferredFont(forTextStyle: .title2)
        heading.isAccessibilityElement = false

        configure(first, title: "First stop", action: #selector(activateStop(_:)))
        configure(second, title: "Second stop", action: #selector(activateStop(_:)))
        configure(third, title: "Third stop", action: #selector(activateStop(_:)))
        configure(permission, title: "Request notifications", action: #selector(requestPermission(_:)))

        configure(focusLabel, text: "Focus 0: none")
        configure(activationLabel, text: "Activations 0: none")
        configure(permissionLabel, text: "Notification permission: idle")

        let status = UIStackView(arrangedSubviews: [focusLabel, activationLabel, permissionLabel])
        status.axis = .vertical
        status.spacing = 8
        status.accessibilityElementsHidden = true

        let stack = UIStackView(arrangedSubviews: [heading, first, second, third, permission, status])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])
        view.accessibilityElements = [first, second, third, permission]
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

    private func configure(_ button: FocusButton, title: String, action: Selector) {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.buttonSize = .large
        button.configuration = configuration
        button.accessibilityLabel = title
        button.addTarget(self, action: action, for: .touchUpInside)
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

    private func recordActivation(_ sender: UIButton) {
        activationCount += 1
        let event = "Activations \(activationCount): \(sender.accessibilityLabel ?? "button")"
        activationLabel.text = event
        NSLog("VoiceOver fixture %@", event)
    }

    @objc private func activateStop(_ sender: UIButton) {
        recordActivation(sender)
    }

    @objc private func requestPermission(_ sender: UIButton) {
        recordActivation(sender)
        showPermissionStatus("requested")

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) {
            [weak self] granted, error in
            let status: String
            if let error {
                status = "error (\(error.localizedDescription))"
            } else {
                status = granted ? "allowed" : "denied"
            }

            DispatchQueue.main.async { [weak self] in
                self?.showPermissionStatus(status)
            }
        }
    }

    private func showPermissionStatus(_ status: String) {
        let event = "Notification permission: \(status)"
        permissionLabel.text = event
        NSLog("VoiceOver fixture %@", event)
    }
}
