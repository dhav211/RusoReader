class WordEndingFactory : ExerciseFactory {
    var attempts: Int
    let word: Word
    let difficultyLevel: Int = 2
    private var wordForm: WordForm? = nil
    private let wordService: WordService
    
    var canBeCreated: Bool {
        return wordForm != nil
    }
    
    init(word: Word, wordService: WordService) {
        self.word = word
        self.attempts = 0
        self.wordService = wordService
        self.wordForm = RandomWordFormSelector.getRandomWordFormForExercise(from: word)
    }
    
    func createExercise() -> ExerciseViewController? {
        guard let wordForm = wordForm else { return nil }
        return WordEndingExerciseView(viewModel: WordEndingExerciseViewModel(word: word, wordForm: wordForm, wordService: wordService))
    }
}
