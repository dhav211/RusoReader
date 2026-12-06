final class DictionaryViewModel {
    private let wordService: WordService
    private let dictionaryService: DictionaryService
    private let sentenceService: SentenceService
    private let speechSynth: SpeechSynth
    
    init(wordService: WordService, dictionaryService: DictionaryService, sentenceService: SentenceService, speechSynth: SpeechSynth) {
        self.wordService = wordService
        self.dictionaryService = dictionaryService
        self.sentenceService = sentenceService
        self.speechSynth = speechSynth
    }
    
    /// Return an ordered list of DictionaryResults based upon the search term. DictionaryResult contains the word id, russian base form with accent, formatted english translation, and a bool value if it's added to the dictionary already
    /// - Parameter searchTerm: A string value which will be used to do a direct comparasion on the first letters of the word forms
    /// - Returns: An ordered list of DictionaryResults based on the search term
    func fetchResults(with searchTerm: String) async -> [DictionaryResult] {
        let simliarWords = await wordService.findSearchTermMatches(with: searchTerm)
        let comparedIds = await dictionaryService.compareWordIds(
            wordIds: simliarWords.map { $0.id }
        )
        
        var results = [DictionaryResult]()
        
        for simliarWord in simliarWords {
            results.append(
                DictionaryResult(
                    id: simliarWord.id,
                    russian: wordService.addStress(to: simliarWord.accented),
                    englishTranslation: simliarWord.translationText,
                    isInDictionary: comparedIds.contains(simliarWord.id)
                )
            )
        }
        
        return Array(results.prefix(20))
    }
    
    func createWordDetailsView(from wordId: Int) -> WordDetailsViewController {
        let wordDetailsViewModel = WordDetailsViewModel(
            wordId: wordId,
            wordService: wordService,
            sentenceService: sentenceService
        )
        
        return WordDetailsViewController(viewModel: wordDetailsViewModel, speechSynth: speechSynth)
    }
}
