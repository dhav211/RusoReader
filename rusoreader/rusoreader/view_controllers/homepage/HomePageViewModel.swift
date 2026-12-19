import Foundation

final class HomePageViewModel {
    private let bookService: BookService
    private let dictionaryService: DictionaryService
    
    var lastOpenedBook: Book? {
        bookService.getLastReadBook()
    }
    
    var hasOverdueExercises: Bool {
        return dictionaryService.hasOverdueWords
    }
    
    init(bookService: BookService, dictionaryService: DictionaryService) {
        self.bookService = bookService
        self.dictionaryService = dictionaryService
    }
}
