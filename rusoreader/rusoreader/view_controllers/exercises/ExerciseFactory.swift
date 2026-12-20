protocol ExerciseFactory {
    var word: Word { get }
    var attempts: Int { get set }
    var canBeCreated: Bool { get }
    func createExercise() -> ExerciseViewController?
}
