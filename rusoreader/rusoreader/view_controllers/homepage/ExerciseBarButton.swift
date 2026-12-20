import UIKit

/// A bar button item for launching the exercises, will display a red dot in the right hand corner indicating you have overdue words to study
final class ExerciseBarButton: UIBarButtonItem {
    var onButtonClicked: (() -> Void)?
    private let iconSize: CGFloat = 28
    private var notifcationBadge: UIImageView?

    override init() {
        super.init()

        customView = makeButtonView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// Enables the red dot notification badge in top right corner, should be called from the viewDidAppear function in the HomePageController
    /// - Parameter hasOverdueWords: A boolean value indicating the dictionary has words that are due for studying
    func enableNoftifactionBadge(_ hasOverdueWords: Bool) {
        if hasOverdueWords && notifcationBadge == nil {
            guard let customView else { return }
            addOverdueNotification(to: customView)
        } else if !hasOverdueWords {
            guard let notifcationBadge else { return }
            notifcationBadge.removeFromSuperview()
            self.notifcationBadge = nil
        }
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

        return button
    }

    private func addOverdueNotification(to container: UIView) {
        notifcationBadge = UIImageView(image: UIImage(systemName: "circle.fill"))
        guard let notifcationBadge else { return }
        
        notifcationBadge.tintColor = .systemRed
        notifcationBadge.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(notifcationBadge)

        let badgeSize = iconSize / 3
        NSLayoutConstraint.activate([
            notifcationBadge.widthAnchor.constraint(equalToConstant: badgeSize),
            notifcationBadge.heightAnchor.constraint(equalToConstant: badgeSize),
            notifcationBadge.topAnchor.constraint(equalTo: container.topAnchor),
            notifcationBadge.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
    }

    @objc private func clicked() {
        onButtonClicked?()
    }
}
