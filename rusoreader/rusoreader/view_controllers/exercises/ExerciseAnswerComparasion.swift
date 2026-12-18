import Foundation

struct ExerciseAnswerComparasion {
    let userAnswer: NSAttributedString
    let actualAnswer: NSAttributedString

    init(userAnswer: NSAttributedString, actualAnswer: NSAttributedString) {
        self.userAnswer = userAnswer
        self.actualAnswer = actualAnswer
    }
    
    init(userAnswer: String, actualAnswer: String) {
        self.userAnswer = NSAttributedString(string: userAnswer)
        self.actualAnswer = NSAttributedString(string: actualAnswer)
    }
    
    init() {
        self.userAnswer = NSAttributedString()
        self.actualAnswer = NSAttributedString()
    }
}
