/// Connected with the App Coordinator, this class is a way to reduce injecting all the services from view controller to view controller. Here the this class knows about the AppServices, which holds every service used in this app, and when the create view controller function is called then the AppServices is used to inject the services into the view controller.
final class ViewControllerFactory {
    let appServices: AppServices

    init(appServices: AppServices) {
        self.appServices = appServices
    }

    func createHomePageController() -> HomePageController {
        return HomePageController(
            viewModel: HomePageViewModel(bookService: appServices.bookService, dictionaryService: appServices.dictionaryService)
        )
    }

    func createExerciseController() -> ExerciseController {
        return ExerciseController(
            dictionaryService: appServices.dictionaryService,
            wordService: appServices.wordService,
            sentenceService: appServices.sentenceService
        )
    }

    func createReaderController(bookToOpen: Book) -> ReaderViewController {
        let readerViewModel = ReaderViewModel(
            wordService: appServices.wordService,
            bookService: appServices.bookService,
            sentenceService: appServices.sentenceService,
            book: bookToOpen
        )

        return ReaderViewController(viewModel: readerViewModel)
    }
    
    func createReaderController(bookToOpenById: Int) -> ReaderViewController? {
        guard let book = appServices.bookService.getBook(by: bookToOpenById) else { return nil }
        
        let readerViewModel = ReaderViewModel(
            wordService: appServices.wordService,
            bookService: appServices.bookService,
            sentenceService: appServices.sentenceService,
            book: book
        )

        return ReaderViewController(viewModel: readerViewModel)
    }
    
    func createSettingsController() -> SettingsViewController {
        return SettingsViewController()
    }
    
    func createLibraryController() -> LibraryViewController {
        let libraryViewModel = LibraryViewModel(bookService: appServices.bookService)
        return LibraryViewController(viewModel: libraryViewModel)
    }
    
    func createDictionaryController() -> DictionaryViewController {
        let dictionaryViewModel = DictionaryViewModel(
            wordService: appServices.wordService,
            dictionaryService: appServices.dictionaryService,
            sentenceService: appServices.sentenceService,
            speechSynth: SpeechSynth()
        )
        return DictionaryViewController(viewModel: dictionaryViewModel)
    }
}
