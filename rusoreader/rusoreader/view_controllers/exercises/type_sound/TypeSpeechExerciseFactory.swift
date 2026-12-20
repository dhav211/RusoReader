final class TypeSpeechExerciseFactory: ExerciseFactory {
    let word: Word
    var attempts: Int
    let difficultyLevel: Int = 3
    private let wordForm: WordForm?
    private let wordService: WordService
    private let speechSynth: SpeechSynth
    
    var canBeCreated: Bool {
        return wordForm != nil
    }
    
    init(word: Word, wordForm: WordForm?, wordService: WordService, speechSynth: SpeechSynth) {
        self.word = word
        self.wordForm = wordForm
        self.wordService = wordService
        self.speechSynth = speechSynth
        self.attempts = 0
    }
    
    func createExercise() -> ExerciseViewController? {
        return TypeSpeechExerciseView(
            viewModel: TypeSpeechExerciseViewModel(
                word: word,
                wordForm: wordForm,
                wordService: wordService
            ),
            speechSynth: speechSynth)
    }
}
