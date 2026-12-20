import Foundation

final class FillInTheBlankFactory: ExerciseFactory {
    let word: Word
    var attempts: Int
    let difficultyLevel: Int = 4
    
    private let wordService: WordService
    private let sentence: String
    private var sentenceWithBlank: String = String()
    private var wordForm: WordForm = WordForm()
    private var wordRange: NSRange = NSRange()
    private var otherChoices = [String]()
    
    private(set) var isSuccessfulyCreated = false
    
    var canBeCreated: Bool {
        return !sentenceWithBlank.isEmpty && wordRange.length > 0
    }
    
    init(word: Word, wordService: WordService, sentence: String) {
        self.word = word
        self.attempts = 0
        self.wordService = wordService
        self.sentence = wordService.removeDatabaseStressMarks(sentence: sentence)
        
        setup(sentence: sentence)
    }
    
    func createExercise() -> ExerciseViewController? {
        return FillInTheBlankExerciseView(
            viewModel: FillInTheBlankExerciseViewModel(
                word: word,
                wordService: wordService,
                wordRange: wordRange,
                wordForm: wordForm,
                sentence: sentence,
                sentenceWithBlank: sentenceWithBlank,
            )
        )
    }

    private func setup(sentence: String) {
        // Break the sentence down into words so we can find the correct word form. We will just return the words that begin with the same letter has the selected word
        let words = sentence.split(separator: " ").filter { w in
            guard let firstLetter = w.first, let wordFirstLetter = word.bare.first else { return false }

            return firstLetter.lowercased() == wordFirstLetter.lowercased()
        }.map {  // Remove any punctuation from the word
            var edited = $0.lowercased()
            let charactersToRemove: Set<Character> = [",", ".", "!", "?", "'"]
            
            edited.removeAll(where: { charactersToRemove.contains($0) } )
            
            return edited
        }
        
        // Brute force compare all word forms to each of the possible words in the sentence
        var hasFoundForm = false
        for form in word.forms {
            for w in words {
                if form.bare == w {
                    wordForm = form
                    hasFoundForm = true
                }
            }
            
            if hasFoundForm {
                break
            }
        }
        
        sentenceWithBlank = sentence
        sentenceWithBlank.removeAll(where: { $0 == "'"})
        
        guard let range = sentenceWithBlank.lowercased().range(of: wordForm.bare) else { return }
        let blankSpacePadding = 4
        let blankSpace = String(repeating: "_", count: word.bare.count + blankSpacePadding)
        
        sentenceWithBlank.replaceSubrange(range, with: blankSpace)
        
        guard let blankRange = sentenceWithBlank.range(of: blankSpace) else { return }
        wordRange = NSRange(blankRange, in: sentenceWithBlank)
        
        otherChoices = wordService.findRandom(by: word.type, limit: 2).map { $0.bare }
        
        isSuccessfulyCreated = true
    }
}
