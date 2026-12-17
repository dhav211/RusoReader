import Foundation

final class TypeSpeechExerciseViewModel: ExerciseViewModel, GradableTypedAnswer, TypedWordGrader {
    let word: Word
    let wordForm: WordForm?
    private let wordService: WordService
    private var didUseHint: Bool = false
    
    init(word: Word, wordForm: WordForm?, wordService: WordService) {
        self.word = word
        self.wordForm = wordForm
        self.wordService = wordService
    }
    
    func calculateResult(_ answer: String) -> ExerciseResult {
        let hintModifier = didUseHint ? 0.25 : 0 // Lower the users score a little if they used a hint
        let answerDifference = StringComparasion.compare(answer.lowercased(), answerWordForm.bare.lowercased())
        let maxDifferenceTolerance = answerWordForm.bare.count > 1 ? max(1, (word.bare.count * 15 + 99) / 100) : 0
        
        if answerDifference == 0 {
            return ExerciseResult(word: word, grade: .correct, score: 1 - hintModifier)
        } else if answerDifference > 0 && answerDifference <= maxDifferenceTolerance {
            return ExerciseResult(word: word, grade: .almost, score: 0.5 - hintModifier)
        } else {
            return ExerciseResult(word: word, grade: .incorrect, score: -0.5)
        }
    }
    
    /// Creates a string with random letters displayed as blanks, the blanks are displayed as underscores
    var hint: String {
        didUseHint = true
        let answerWordForm = answerWordForm
        var hint = ""
        
        // hint counts will let the while loop know when to exit
        let maxLetterHints: Int = max(answerWordForm.bare.count / 2, 1)
        let minLetterHints: Int = max(answerWordForm.bare.count / 4, 1)
        var currentHints = 0
        
        var attempts = 0
        let maxAttempts = 10
        
        repeat {
            currentHints = 0
            hint = ""
            for i in 0..<answerWordForm.bare.count {
                let currentIndex = answerWordForm.bare.index(answerWordForm.bare.startIndex, offsetBy: i)
                
                if Bool.random() && currentHints < maxLetterHints {
                    currentHints += 1
                    
                    // if the last letter was an underscore then add a space
                    if let lastHint = hint.last, lastHint == "_" {
                        hint.append(" ")
                    }
                    hint.append(answerWordForm.bare[currentIndex])
                } else {
                    // unless it's the first letter, an underscore should always have a space before it
                    if i > 0 {
                        hint.append(" ")
                    }
                    hint.append("_")
                }
            }
            
            attempts += 1
            if attempts == maxAttempts {
                break
            }
        } while currentHints < minLetterHints
        
        if attempts == maxAttempts {
            var fallbackHint = String(word.bare.prefix(1))
            for _ in word.bare.dropFirst() {
                fallbackHint.append(" _")
            }
            return fallbackHint
        }
        
        return hint
    }
    
    /// An accented string that should help the speech synth pronounce the word correctly
    var spokenText: String {
        let stressedForm = if let wordForm {
            wordService.addStress(to: wordForm.accented)
        } else {
            wordService.addStress(to: word.accented)
        }
        
        if let firstForm = stressedForm.split(separator: ",").first {
            return String(firstForm)
        }
        
        return stressedForm
        
    }
    
    /// If the word form is nil then we will just create a new word form and assign the the word's values. This happens on adverbs and others
    var answerWordForm : WordForm {
        if let wordForm {
            wordForm
        } else {
            WordForm(bare: word.bare, accented: word.accented, form: .base)
        }
    }
}
