import UIKit

final class HomePageViewModel {
    private let bookService: BookService
    private let dictionaryService: DictionaryService
    
    var lastOpenedBook: Book? {
        bookService.getLastReadBook()
    }
    
    var hasOverdueExercises: Bool {
        return dictionaryService.hasOverdueWords
    }
    
    var phoneWidthIgnoringOrientation: CGFloat {
        return min(UIScreen.main.bounds.height, UIScreen.main.bounds.width)
    }
    
    init(bookService: BookService, dictionaryService: DictionaryService) {
        self.bookService = bookService
        self.dictionaryService = dictionaryService
    }
    
    func getWordStatsContainer() async -> WordStatsContainer {
        return await dictionaryService.createWordStatsContainer()
    }
}
