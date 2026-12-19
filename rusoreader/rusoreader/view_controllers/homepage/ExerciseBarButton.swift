import UIKit

/// A bar button item for launching the exercises, will display a red dot in the right hand corner indicating you have overdue words to study
final class ExerciseBarButton: UIBarButtonItem {
    private let onButtonClicked: () -> Void
    private let hasOverdueWords: Bool
    private let iconSize: CGFloat = 28

    init(hasOverdueWords: Bool,onButtonClicked: @escaping () -> Void) {
        self.hasOverdueWords = hasOverdueWords
        self.onButtonClicked = onButtonClicked

        super.init()

        customView = makeButtonView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func makeButtonView() -> UIView {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "brain.head.profile"), for: .normal)
        button.tintColor = .label
        button.addTarget(self, action: #selector(clicked), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: iconSize),
            button.heightAnchor.constraint(equalToConstant: iconSize)
        ])

        if hasOverdueWords {
            addOverdueNotification(to: button)
        }

        return button
    }

    private func addOverdueNotification(to container: UIView) {
        let notificationImage = UIImageView(image: UIImage(systemName: "circle.fill"))
        notificationImage.tintColor = .systemRed
        notificationImage.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(notificationImage)

        let badgeSize = iconSize / 3
        NSLayoutConstraint.activate([
            notificationImage.widthAnchor.constraint(equalToConstant: badgeSize),
            notificationImage.heightAnchor.constraint(equalToConstant: badgeSize),
            notificationImage.topAnchor.constraint(equalTo: container.topAnchor),
            notificationImage.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
    }

    @objc private func clicked() {
        onButtonClicked()
    }
}
