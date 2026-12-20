import UIKit

class ExerciseController : UIPageViewController {
    let dictionaryService: DictionaryService
    let wordService: WordService
    let sentenceService: SentenceService
    let coordinator: ExerciseCoordinator
    
    init(dictionaryService: DictionaryService, wordService: WordService, sentenceService: SentenceService) {
        self.dictionaryService = dictionaryService
        self.wordService = wordService
        self.sentenceService = sentenceService
        self.coordinator = ExerciseCoordinator(dictionaryService: dictionaryService, wordService: wordService, sentenceService: sentenceService)
        
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal)
        
        coordinator.onLoadNextExercise = { [weak self] in self?.loadNextExercise() }
        coordinator.onShowSummary = { [weak self] (exerciseSummaries: [ExerciseSummary]) in
            self?.showSummary(exerciseSummaries)
        }
        coordinator.createExercises()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        guard let exercise = coordinator.nextExercise else {
            navigationController?.popViewController(animated: true)
            return
        }
        setViewControllers([exercise as UIViewController], direction: .forward, animated: false)
    }
    
    private func loadNextExercise() {
        guard let exercise = coordinator.nextExercise else {
            navigationController?.popViewController(animated: true)
            return
        }
        setViewControllers([exercise as UIViewController], direction: .forward, animated: true)
    }

    private func showSummary(_ exerciseSummaries: [ExerciseSummary]) {
        let summary = ExerciseSummaryView()
        summary.configure(exerciseSummaries)
        setViewControllers([summary], direction: .forward, animated: true)
    }
}
