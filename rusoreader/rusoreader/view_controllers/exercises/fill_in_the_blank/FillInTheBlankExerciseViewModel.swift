import Foundation

final class FillInTheBlankExerciseViewModel: ExerciseViewModel, TypedWordGrader, GradableTypedAnswer {
    let word: Word
    
    let sentenceWithBlank: String
    let wordForm: WordForm
    let wordRange: NSRange
    let otherChoices: [String]
    
    private let wordService: WordService
    
    init(word: Word, wordService: WordService, wordRange: NSRange, wordForm: WordForm, sentenceWithBlank: String, otherChoices: [String]) {
        self.word = word
        self.wordService = wordService
        self.wordRange = wordRange
        self.wordForm = wordForm
        self.sentenceWithBlank = sentenceWithBlank
        self.otherChoices = otherChoices
    }
    
    func calculateResult(_ answer: String) -> ExerciseResult {
        let stems = wordService
            .getWordStems(of: word)
            .map { return $0.replacingOccurrences(of: "ё", with: "е") } // Remove the ё so users don't get it wrong for not using it
        
        let results = grade(answer: answer, wordForm: wordForm, stems: stems)

        // check the results array to see if we succeded or failed in the exercise
        // this is in a particular order or operations, we first must check if there are any correct results, then move down.
        if results.contains(.correct) {
            return ExerciseResult(word: word, grade: .correct, score: -1)
        } else if results.contains(.almost) {
            return ExerciseResult(word: word, grade: .almost, score: -0.5)
        } else if results.contains(.incorrect) {
            return ExerciseResult(word: word, grade: .incorrect, score: 1)
        } else {
            return ExerciseResult(word: word, grade: .error, score: 0)
        }
    }
}
