import UIKit

protocol GradableTypedAnswer {
    var wordForm: WordForm { get }
    func calculateResult(_ answer: String) -> ExerciseResult
}

protocol SubmittableExercise {
    func onSubmit()
}

protocol TypedAnswerSubmittableExercise: SubmittableExercise {
    var gradableAnswer: any GradableTypedAnswer { get }
}

extension TypedAnswerSubmittableExercise where Self: UserTypedExerciseViewController {
    func onSubmit() {
        view.endEditing(true)
        if let submitButton {
            submitButton.isHidden = true
        }
        guard let answer = answerField.cleanedText else { return }
        let result = gradableAnswer.calculateResult(answer)
        completionDelegate?.grade(result: result)

        // Take the users inputed answer then compare it to the actual answer while bolding and underlining incorrect letters
        let attributedAnswer = result.grade != .correct
            ? NSAttributedString.highlightedAnswer(from: answer, wordForm: gradableAnswer.wordForm)
            : nil

        guard let completionBanner else { return }

        completionBanner.open(exerciseResult: result, actualAnswer: attributedAnswer) { [weak self] in
            self?.completionDelegate?.next()
        }
    }
}
