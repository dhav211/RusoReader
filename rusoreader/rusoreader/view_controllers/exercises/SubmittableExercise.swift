import UIKit

protocol GradableTypedAnswer {
    var wordForm: WordForm? { get }
    func calculateResult(_ answer: String) -> ExerciseResult
}

protocol SubmittableExercise {
    func onSubmit()
}

protocol TypedAnswerSubmittableExercise: SubmittableExercise {
    var gradableAnswer: any GradableTypedAnswer { get }
    func onKeyboardClosed()
}

extension TypedAnswerSubmittableExercise where Self: UserTypedExerciseViewController {
    func onSubmit() {
        view.endEditing(true)
        if let submitButton {
            submitButton.isHidden = true
        }
        
        guard let answer = answerField.cleanedText else { return }
        var result = gradableAnswer.calculateResult(answer)
        result.answerComparasion = createFeedback()
        completionDelegate?.grade(result: result)

        guard let completionBanner else { return }

        completionBanner.open(
            exerciseResult: result,
            actualAnswer: result.grade != .correct && gradableAnswer.wordForm != nil
            ? NSAttributedString.highlightedAnswer(from: answer, wordForm: gradableAnswer.wordForm ?? WordForm())
            : nil
        ) { [weak self] in
            self?.completionDelegate?.next()
        }
    }
    
    func onKeyboardClosed() {
        onSubmit()
    }
}
