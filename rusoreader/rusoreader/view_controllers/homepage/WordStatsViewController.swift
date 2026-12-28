import UIKit

final class WordStatsViewController: UIViewController {
    private let titleLabel = UILabel()
    private let wordStatStack = UIStackView()

    init() {
        super.init(nibName: nil, bundle: nil)
        
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        titleLabel.font = UIFont.preferredFont(forTextStyle: .title2)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        wordStatStack.axis = .vertical
        wordStatStack.spacing = 16
        wordStatStack.distribution = .fillEqually
        wordStatStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(wordStatStack)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            titleLabel.heightAnchor.constraint(equalToConstant: 75),
            wordStatStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            wordStatStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4),
            wordStatStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            wordStatStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4)
        ])
    }
    
    func configure(titleText: String, stats: [WordStat]) {
        titleLabel.text = titleText
        
        for i in 0..<5 {
            let statContainer = UIView()
            wordStatStack.addArrangedSubview(statContainer)
            
            // If there are less than five words then just draw an empty view so our words will appear at the top of the stackview
            if i < stats.count {
                let stat = stats[i]
                let wordLayoutGuide = UILayoutGuide()
                statContainer.addLayoutGuide(wordLayoutGuide)
                
                let wordLabel = UILabel()
                wordLabel.text = stat.russian
                wordLabel.translatesAutoresizingMaskIntoConstraints = false
                statContainer.addSubview(wordLabel)
                
                let translationLabel = UILabel()
                translationLabel.text = stat.translation
                translationLabel.translatesAutoresizingMaskIntoConstraints = false
                statContainer.addSubview(translationLabel)

                // Draw a thin line under each word
                let separatorView = UIView()
                separatorView.backgroundColor = .separator
                separatorView.translatesAutoresizingMaskIntoConstraints = false
                view.addSubview(separatorView)
                
                NSLayoutConstraint.activate([
                    separatorView.leadingAnchor.constraint(equalTo: statContainer.leadingAnchor),
                    separatorView.trailingAnchor.constraint(equalTo: statContainer.trailingAnchor),
                    separatorView.heightAnchor.constraint(equalToConstant: 1),
                    wordLabel.widthAnchor.constraint(equalToConstant: 175),
                    wordLabel.leadingAnchor.constraint(equalTo: wordLayoutGuide.leadingAnchor),
                    wordLabel.centerYAnchor.constraint(equalTo: wordLayoutGuide.centerYAnchor),
                    translationLabel.leadingAnchor.constraint(equalTo: wordLabel.trailingAnchor, constant: 8),
                    translationLabel.trailingAnchor.constraint(equalTo: wordLayoutGuide.trailingAnchor),
                    translationLabel.centerYAnchor.constraint(equalTo: wordLayoutGuide.centerYAnchor),
                    separatorView.bottomAnchor.constraint(equalTo: statContainer.bottomAnchor)
                ])
            }
        }
    }
}
