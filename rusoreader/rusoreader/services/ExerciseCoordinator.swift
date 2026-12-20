import Foundation

enum ExerciseCoordinatorError: Error {
    case incorrectWordAmountInDictionary
}

enum ExerciseType {
    case flashcard
    case wordEnding
    case wordEndingMultipleChoice
    case stressChoice
    case translationMultipleChoice
    case typeSpeech
    case fillInTheBlank
}

class ExerciseCoordinator {
    private var exercises = [ExerciseFactory]()
    private let dictionaryService: DictionaryService
    private let wordService: WordService
    private let sentenceService: SentenceService
    private let speechSynth: SpeechSynth
    private var summaries = [Int:ExerciseSummary]()
    
    var onLoadNextExercise: (() -> Void)?
    var onShowSummary: (([ExerciseSummary]) -> Void)?
    
    init(dictionaryService: DictionaryService, wordService: WordService, sentenceService: SentenceService) {
        self.dictionaryService = dictionaryService
        self.wordService = wordService
        self.sentenceService = sentenceService
        self.speechSynth = SpeechSynth()
    }
    
    
    /// Pop the first exercise factory from the exercise array and from here we will turn it into an exercise view controller
    var nextExercise: ExerciseViewController? {
        guard let exerciseFactory = exercises.first else { return nil}
        guard let exercise = exerciseFactory.createExercise() else { return nil }
        exercise.completionDelegate = self
        return exercise
    }
    
    /// Create exercises on 10 words, this will create the factories, which hold all the information to create the exercise view controllers
    func createExercises() {
        var rounds = Array(repeating: [ExerciseFactory](), count: 3)
        let exerciseWords = dictionaryService.wordsForExercise()

        for exerciseWord in exerciseWords {
            let factories: [ExerciseFactory] = {
                switch exerciseWord.userLevel {
                    case .new:
                    return createExerciseFactories(for: exerciseWord, types: [.flashcard, .wordEndingMultipleChoice])
    
                    case .unfamiliar:
                    return createExerciseFactories(for: exerciseWord, types: [.wordEndingMultipleChoice, .wordEnding, .translationMultipleChoice])
    
                    case .familiar:
                    return createExerciseFactories(for: exerciseWord, types: [.wordEnding, .stressChoice, .translationMultipleChoice, .typeSpeech])
    
                    case .fluent:
                    return createExerciseFactories(for: exerciseWord, types: [.wordEnding, .typeSpeech, .fillInTheBlank])
                }
            }()

            for i in 0..<factories.count {
            if (i > 2) { break } // the rounds array only has 3 indices
               rounds[i].append(factories[i]) 
            }
        }

        // Add all the rounds together and then sort them by difficutly
        exercises = (rounds[0].shuffled() + rounds[1].shuffled() + rounds[2].shuffled()).sorted(by: { $0.difficultyLevel < $1.difficultyLevel })
    }
    
    private func createExerciseFactories(for exerciseWord: ExerciseWord, types: [ExerciseType]) -> [ExerciseFactory] {
        var factories = [ExerciseFactory]()
        
        // We will only create 2 types of exercises for each word, so shuffle the types and then return the first 2 elements, if there is less than 2 types we will just choose them all
        for type in types.shuffled()[0..<min(2, types.count)] {
            switch type {
            case .flashcard:
                if !exerciseWord.word.translations.isEmpty {
                    let sentence = sentenceService.findSingleSentence(by: exerciseWord.word.id)
                    factories.append(
                        FlashcardFactory(
                            word: exerciseWord.word,
                            sentence: sentence?.text ?? "",
                            flashcardExerciseViewModel: FlashcardExerciseViewModel(
                                word: exerciseWord.word,
                                sentence: sentence?.text ?? "",
                                wordService: wordService,
                                sentenceService: sentenceService
                            ),
                            speechSynth: speechSynth
                        )
                    )
                }
                
            case .wordEnding:
                if exerciseWord.canBeDeclined {
                    let factory = WordEndingFactory(
                        word: exerciseWord.word,
                        wordService: wordService
                    )
                    
                    if factory.canBeCreated {
                        factories.append(factory)
                    }
                }
            case .wordEndingMultipleChoice:
                if exerciseWord.canBeDeclined {
                    let factory = WordEndingMultipleChoiceFactory(
                        word: exerciseWord.word,
                        wordService: wordService
                    )
                    
                    if factory.canBeCreated {
                        factories.append(factory)
                    }
                }
            case .stressChoice:
                if wordService.hasMultipleVowels(exerciseWord.word) {
                    let factory = StressChoiceExerciseFactory(
                        word: exerciseWord.word,
                        wordService: wordService,
                        speechSynth: speechSynth
                    )
                    
                    if factory.canBeCreated {
                        factories.append(factory)
                    }
                }
            case .translationMultipleChoice:
                if !exerciseWord.word.translations.isEmpty {
                    let factory = TranslationMultipleChoiceExerciseFactory(
                        word: exerciseWord.word,
                        dictionaryService: dictionaryService,
                        wordService: wordService
                    )
                    
                    if factory.canBeCreated {
                        factories.append(factory)                        
                    }
                }
            case .typeSpeech:
                factories.append(
                    TypeSpeechExerciseFactory(
                        word: exerciseWord.word,
                        wordForm: RandomWordFormSelector.getRandomWordFormForExercise(from: exerciseWord.word),
                        wordService: wordService,
                        speechSynth: speechSynth
                    )
                )
            case .fillInTheBlank:
                let sentences = wordService.findSentences(by: exerciseWord.id)
                if !sentences.isEmpty || !exerciseWord.canBeDeclined {
                    guard let firstSentence = sentences.first else { continue }
                    let factory = FillInTheBlankFactory(word: exerciseWord.word, wordService: wordService, sentence: firstSentence.text)
                    
                    if factory.isSuccessfulyCreated {
                        factories.append(FillInTheBlankFactory(word: exerciseWord.word, wordService: wordService, sentence: firstSentence.text))
                    }
                }
            }
        }
        
        return factories
    }
}

extension ExerciseCoordinator: CompletedExerciseDelegate {
    func next() {
        if exercises.isEmpty {
            onShowSummary?(Array(summaries.values))
        } else {
            onLoadNextExercise?()
        }
    }
    
    func grade(result: ExerciseResult) {
        var exercise = exercises.removeFirst()
        
        switch result.grade {
        case .correct:
            if exercise.attempts == 0 { // On the first attempt we will set the new due date     
                dictionaryService.update(
                    word: result.word, 
                    scoreChangeAmount: result.score, 
                    newDueDate: addDaysToTodaysDate(
                        numberOfDays: dictionaryService.daysUntilNextDueDate(
                            wordId: result.word.id, 
                            exerciseScoreAmount: result.score
                        )
                    )
                )
            } else { // On the second and up attempts we have already set the new due date
                dictionaryService.updateScore(word: result.word, scoreChangeAmount: result.score)
            }
            
        case .incorrect, .almost:
            if exercise.attempts <= 1 { // We won't don't need to punish the player for getting it wrong more than once
                dictionaryService.update(
                    word: result.word, 
                    scoreChangeAmount: result.score, 
                    newDueDate: addDaysToTodaysDate(
                        numberOfDays: dictionaryService.daysUntilNextDueDate(
                            wordId: result.word.id, 
                            exerciseScoreAmount: result.score
                        )
                    )
                )
            } else { // Update the times  appeared variable only, as this isn't a direct punishment but will have effect on due date generation
                dictionaryService.increaseTimesAppeared(word: result.word)
            }

            exercise.attempts += 1
            exercises.append(exercise)

        case .error: // Rarely if ever should hit here, but just move past the exercise without updating the score
            print("Error: Failed to grade \(exercise.word.bare)")
        }
        
        // On the first attempt of the word, create a summary of the exercise to be presented at the end of the session
        if summaries[exercise.word.id] == nil {
            summaries[exercise.word.id] = ExerciseSummary(
                word: wordService.addStress(to: exercise.word.accented),
                isCorrect: result.grade == .correct,
                answerComparsion: result.grade != .correct ? result.answerComparasion : nil,
                score: dictionaryService.getDisplayScore(for: exercise.word)
            )
        }
    }

    private func addDaysToTodaysDate(numberOfDays: Int) -> Date {
        let secondsToAdd = TimeInterval(60 * 60 * 24 * numberOfDays)
        return Date.now + secondsToAdd
    }
}
