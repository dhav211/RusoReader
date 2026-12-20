protocol ExerciseFactory {
    var word: Word { get }
    var attempts: Int { get set }
    var difficultyLevel: Int { get } // Lower number means less difficult
    var canBeCreated: Bool { get } // A computed value making sure the exercise factory won't create a nil exercise
    func createExercise() -> ExerciseViewController?
}
