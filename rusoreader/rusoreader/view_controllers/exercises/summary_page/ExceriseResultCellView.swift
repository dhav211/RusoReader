import UIKit

final class ExceriseResultCellView: UITableViewCell {
    static let reuseIdentifier = "ExerciseResult"
    
    private let wordLabel = UILabel()
    private let successImage = UIImageView()
    private let masteryBar = MasteryBarView()
    private let answerComparasionView = AnswerComparasionView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        let wordStack = UIStackView()
        wordStack.axis = .horizontal
        wordStack.spacing = 4
        wordStack.addArrangedSubview(successImage)
        wordStack.addArrangedSubview(wordLabel)
        wordLabel.font = UIFont.preferredFont(forTextStyle: .title1)

        answerComparasionView.isHidden = true

        // UIStackView's default .fill alignment would otherwise stretch masteryBar
        // to the full content width, so it's wrapped in a container that only
        // pins its leading/top/bottom edges, leaving its own width constraint intact.
        let masteryBarWrapper = UIView()
        masteryBarWrapper.translatesAutoresizingMaskIntoConstraints = false
        masteryBar.translatesAutoresizingMaskIntoConstraints = false
        masteryBarWrapper.addSubview(masteryBar)
        NSLayoutConstraint.activate([
            masteryBar.leadingAnchor.constraint(equalTo: masteryBarWrapper.leadingAnchor),
            masteryBar.topAnchor.constraint(equalTo: masteryBarWrapper.topAnchor),
            masteryBar.bottomAnchor.constraint(equalTo: masteryBarWrapper.bottomAnchor)
        ])

        let contentStack = UIStackView(arrangedSubviews: [wordStack, answerComparasionView, masteryBarWrapper])
        contentStack.axis = .vertical
        contentStack.spacing = 4
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)

        NSLayoutConstraint.activate([
            successImage.widthAnchor.constraint(equalToConstant: 32),
            successImage.heightAnchor.constraint(equalToConstant: 32),
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8)
        ])
    }

    func configure(wordText: String, wasCorrect: Bool, answerComparasion: ExerciseAnswerComparasion?, score: Int) {
        wordLabel.text = wordText
        successImage.image = UIImage(systemName: wasCorrect ? "checkmark" : "xmark")
        masteryBar.configure(masteryLevel: score)
        
        if let answerComparasion {
            answerComparasionView.actualAnswer.attributedText = answerComparasion.actualAnswer
            answerComparasionView.userAnswer.attributedText = answerComparasion.userAnswer
            answerComparasionView.isHidden = false
        }
    }
}
