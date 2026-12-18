struct ExerciseSummary {
    let word: String
    let isCorrect: Bool
    // If incorrect this will let the user know the difference between their answer and correct answer
    let answerComparsion: ExerciseAnswerComparasion?
    // Inverted from database score, 0-10, 10 being mastered
    let score: Int
}
