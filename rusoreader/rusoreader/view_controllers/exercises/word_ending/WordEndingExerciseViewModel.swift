import Foundation

final class WordEndingExerciseViewModel : ExerciseViewModel, TypedWordGrader, GradableTypedAnswer {
    let word: Word
    let wordForm: WordForm?
    private let wordService: WordService
    
    init(word: Word, wordForm: WordForm, wordService: WordService) {
        self.word = word
        self.wordForm = wordForm
        self.wordService = wordService
    }
    
    /// Compares what the user submits to the actual answer. The ending of the word is weighted heavier than the stem of the word as that is what this exercise is focusing on
    /// - Parameter answer: A string value which is submited from a text field by the user
    /// - Returns: The grade the user will see and the associated score which will affect the spaced repetion algorithim
    func calculateResult(_ answer: String) -> ExerciseResult {
        guard let wordForm else { return ExerciseResult.error() }
        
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
            return ExerciseResult.error()
        }
    }

    var accentedBaseFormText: String {
        return wordService.addStress(to: word.accented)
    }
    
    var accentedWordFormText: String {
        guard let wordForm else { return word.accented }
        return wordService.addStress(to: wordForm.accented)
    }

    var formText: String {
        guard let wordForm else { return "Error" }
        return wordForm.formText
    }
    
    var wordFormBare: String {
        guard let wordForm else { return word.bare }
        return wordForm.bare
    }
}
