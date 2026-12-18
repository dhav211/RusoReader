import UIKit

final class AnswerComparasionView: UIStackView {
    let userAnswer = UILabel()
    let actualAnswer = UILabel()
    
    init() {
        super.init(frame: .zero)
        setup()
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        let comparasionStack = UIStackView()
        comparasionStack.axis = .vertical
        comparasionStack.spacing = 4
        addArrangedSubview(comparasionStack)
        
        let userAnswerStack = UIStackView()
        userAnswerStack.axis = .horizontal
        comparasionStack.addArrangedSubview(userAnswerStack)
        
        let userAnswerHeader = UILabel()
        userAnswerHeader.text = "Incorrect:"
        userAnswerHeader.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        userAnswerStack.addArrangedSubview(userAnswerHeader)
        userAnswerStack.addArrangedSubview(userAnswer)
        
        let actualAnswerStack = UIStackView()
        actualAnswerStack.axis = .horizontal
        comparasionStack.addArrangedSubview(actualAnswerStack)
        
        let actualAnswerHeader = UILabel()
        actualAnswerHeader.text = "Correct:"
        actualAnswerHeader.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        actualAnswerStack.addArrangedSubview(actualAnswerHeader)
        actualAnswerStack.addArrangedSubview(actualAnswer)
        
        userAnswer.numberOfLines = 0
        actualAnswer.numberOfLines = 0
        
        NSLayoutConstraint.activate([
            userAnswerHeader.widthAnchor.constraint(equalToConstant: 125),
            actualAnswerHeader.widthAnchor.constraint(equalToConstant: 125)
        ])
    }
    
    func setAnswers(comparasion: ExerciseAnswerComparasion) {
        userAnswer.attributedText = comparasion.userAnswer
        actualAnswer.attributedText = comparasion.actualAnswer
    }
}
