class FlashcardFactory: ExerciseFactory {
    var attempts: Int
    let word: Word
    let difficultyLevel: Int = 0
    private let flashcardExerciseViewModel: FlashcardExerciseViewModel
    private let speechSynth: SpeechSynth
    
    var canBeCreated: Bool {
        return true
    }
    
    init(word: Word, sentence: String, flashcardExerciseViewModel: FlashcardExerciseViewModel, speechSynth: SpeechSynth) {
        self.word = word
        self.attempts = 0
        self.flashcardExerciseViewModel = flashcardExerciseViewModel
        self.speechSynth = speechSynth
    }
    
    func createExercise() -> ExerciseViewController? {
        return FlashcardExerciseView(viewModel: flashcardExerciseViewModel, speechSynth: speechSynth)
    }
}
