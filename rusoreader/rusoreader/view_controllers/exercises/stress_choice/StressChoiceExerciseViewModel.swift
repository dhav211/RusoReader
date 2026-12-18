import UIKit

final class StressChoiceExerciseViewModel: ExerciseViewModel {
     let word: Word
     let stressedWordChoices: [MultipleChoiceButtonData]
     private let wordService: WordService

    init(word: Word, wordService: WordService, incorrectStressVariations: [String]) {
        let numberOfIncorrectVariations = min(3, incorrectStressVariations.count)
        let combinedChoices = Array(incorrectStressVariations.sorted()[0..<numberOfIncorrectVariations]) + [word.accented]
        self.word = word
        self.stressedWordChoices = combinedChoices
            .sorted().map { return ($0, wordService.addStress(to: $0)) }
            .map { return MultipleChoiceButtonData(buttonText: $0.1, isCorrect: $0.0 == word.accented) }
        self.wordService = wordService
    }

    /// The button data from the selected multiple choice button
    /// - Parameter answer: A boolean value where true is correct and false is incorrect
    /// - Returns: An exercise result with the grade and the score
    func calculateResult(_ answer: Bool) -> ExerciseResult {
        if answer {
            return ExerciseResult(word: word, grade: .correct, score: -0.25)
        } else {
            return ExerciseResult(word: word, grade: .incorrect, score: 0.25)
        }
    }

    var correctStressedForm: String {
        return wordService.addStress(to: word.accented)
    }
     
     func createUnderlinedComparasion(incorrect: String, correct: String) -> ExerciseAnswerComparasion {
         let attributedIncorrect = underlinedStress(in: incorrect)
         let attributedCorrect = underlinedStress(in: correct)

         return ExerciseAnswerComparasion(userAnswer: attributedIncorrect, actualAnswer: attributedCorrect)
     }

     /// Bolds and underlines the stressed vowel in a word. The stressed vowel is represented as the base vowel
     /// followed by a unicode combining acute accent (U+0301), which together form a single grapheme cluster.
     /// - Parameter word: A word containing a stressed vowel with a combining acute accent
     /// - Returns: An attributed string with the stressed vowel bolded and underlined
     private func underlinedStress(in word: String) -> NSAttributedString {
         let attributedWord = NSMutableAttributedString(string: word)
         let defaultFont = UIFont.systemFont(ofSize: UIFont.labelFontSize)

         guard let accentMarkRange = word.range(of: "\u{0301}") else { return attributedWord }
         let stressedVowelIndex = word.index(before: accentMarkRange.lowerBound)
         let stressedVowelRange = NSRange(stressedVowelIndex..<accentMarkRange.upperBound, in: word)

         attributedWord.addAttributes(
             [
                 .underlineStyle: NSUnderlineStyle.single.rawValue,
                 .font: UIFont.boldSystemFont(ofSize: defaultFont.pointSize)
             ],
             range: stressedVowelRange
         )

         return attributedWord
     }
 }
