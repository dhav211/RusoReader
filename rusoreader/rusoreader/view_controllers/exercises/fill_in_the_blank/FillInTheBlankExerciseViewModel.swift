import Foundation

final class FillInTheBlankExerciseViewModel: ExerciseViewModel, TypedWordGrader, GradableTypedAnswer {
    let word: Word
    let sentence: String
    let sentenceWithBlank: String
    let wordForm: WordForm?
    let wordRange: NSRange
    
    private let wordService: WordService
    
    init(word: Word, wordService: WordService, wordRange: NSRange, wordForm: WordForm, sentence: String, sentenceWithBlank: String) {
        self.word = word
        self.wordService = wordService
        self.wordRange = wordRange
        self.wordForm = wordForm
        self.sentence = sentence
        self.sentenceWithBlank = sentenceWithBlank
    }
    
    func createSentenceWithUserAnswer(answerFieldText: String) -> String {
        let startIndex = sentenceWithBlank.startIndex
        let endIndex = sentenceWithBlank.endIndex

        let sentenceFirstHalfIndex = sentenceWithBlank.index(startIndex, offsetBy: wordRange.lowerBound)
        let sentenceSecondHalfIndex = sentenceWithBlank.index(
            endIndex, offsetBy: -(sentenceWithBlank.count - wordRange.upperBound)
        )
        
        return String(
            sentenceWithBlank[startIndex..<sentenceFirstHalfIndex]
            + answerFieldText
            + sentenceWithBlank[sentenceSecondHalfIndex..<endIndex]
        )
    }
    
    func createHighlightedWordInSentence(
        attributes: [NSAttributedString.Key : Any],
        sentence: String,
        wordToHighlight: String
    ) -> NSAttributedString? {
        guard let userAnswerRange = sentence.lowercased().range(of: wordToHighlight.lowercased()) else { return nil }
        let wordRange = NSRange(userAnswerRange, in: sentence)

        var wordRanges: [NSRange] = []
        let fullRange = NSRange(sentence.startIndex..<sentence.endIndex, in: sentence)
        (sentence as NSString).enumerateSubstrings(in: fullRange, options: .byWords) { _, range, _, _ in
            wordRanges.append(range)
        }

        guard let highlightedWordIndex = wordRanges.firstIndex(where: { NSIntersectionRange($0, wordRange).length > 0 }) else {
            return nil
        }

        let contextStartIndex = max(0, highlightedWordIndex - 2)
        let contextEndIndex = min(wordRanges.count - 1, highlightedWordIndex + 2)
        let contextStart = wordRanges[contextStartIndex].location
        let contextEnd = wordRanges[contextEndIndex].location + wordRanges[contextEndIndex].length
        let contextRange = NSRange(location: contextStart, length: contextEnd - contextStart)

        let leadingEllipsis = contextStartIndex > 0 ? "… " : ""
        let trailingEllipsis = contextEndIndex < wordRanges.count - 1 ? " …" : ""

        let highlightable = NSMutableAttributedString(
            string: leadingEllipsis + (sentence as NSString).substring(with: contextRange) + trailingEllipsis
        )
        highlightable.addAttributes(
            attributes,
            range: NSRange(
                location: wordRange.location - contextStart + (leadingEllipsis as NSString).length,
                length: wordRange.length
            )
        )

        return highlightable
    }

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
}
