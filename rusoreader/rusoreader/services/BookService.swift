import Foundation
import ZIPFoundation

enum BookServiceError: Error {
    case failedToStartAccessingSecurityScopedResource
    case bookAlreadyAdded(bookTitle: String)
    case failedToParse
    case urlContainsNoBookFiles
    case unzippingError(message: String)
}

class BookService {
    private let bookRepo: BookRepository
    private let zippedBookHandler = ZippedBookHandler()
    
    init(bookRepo: BookRepository) {
        self.bookRepo = bookRepo
    }
    
    /// Extracts the data from a book object, currently supports epub
    /// - Parameter url: The url on the device to the book
    /// - Returns: If successful it will return a parsed book, if an error as occured then a nil will be returned.
    func parseBook(from url: URL) async throws -> Book {
        if url.startAccessingSecurityScopedResource() {
            defer { url.stopAccessingSecurityScopedResource() }

            let parsedBook: ParsedBook? = try await {
                if url.path().hasSuffix(".epub") {
                    let epubParser = EpubParser()
                    return try await epubParser.parse(from: try Data(contentsOf: url))
                } else if url.path().hasSuffix(".fb2") {
                    let fb2Parser = Fb2Parser()
                    return try await fb2Parser.parse(from: try Data(contentsOf: url))
                } else if url.path().hasSuffix(".zip") { // Zip files must be extracted before sending to parser
                    do {
                        try zippedBookHandler.checkFile(url) // Confirm that the zip file is actually a valid book to parse
                        let extractedBook = try zippedBookHandler.extract(from: url)
                        let parser: EbookParser = {
                            switch extractedBook.bookType {
                            case .epub:
                                return EpubParser()
                            case .fb2:
                                return Fb2Parser()
                            }
                        }()
                        return try await parser.parse(from: extractedBook.data)
                    } catch ZippedBookHandler.ZippedBookError.failureToUnzip {
                        throw BookServiceError.unzippingError(message: "Failed to unzip the book file")
                    } catch ZippedBookHandler.ZippedBookError.noBook {
                        throw BookServiceError.unzippingError(message: "There wasn't a book in the file")
                    } catch ZippedBookHandler.ZippedBookError.moreThanOneBook {
                        throw BookServiceError.unzippingError(message: "There was more than one book in the file")
                    }
                }
                
                return nil
            }()
            
            guard let parsedBook else { throw BookServiceError.failedToParse }
            
            if bookRepo.isBookAdded(isbn: parsedBook.book.isbn, uuid: parsedBook.book.uuid) {
                throw BookServiceError.bookAlreadyAdded(bookTitle: parsedBook.book.title)
            }
            
            return try bookRepo.saveBook(parsedBook: parsedBook)
        } else {
            throw BookServiceError.failedToStartAccessingSecurityScopedResource
        }
    }
    
    func getBook(by id: Int) -> Book? {
        return bookRepo.findBookBy(by: id)
    }
    
    func getAllBooks() -> [Book] {
        return bookRepo.getAllBooks()
    }
    
    func getLastReadBook() -> Book? {
        return bookRepo.getLastReadBook()
    }
    
    func removeBook(by id: Int) throws {
        try bookRepo.removeBook(by: id)
    }

    func update(book: Book) throws {
        try bookRepo.updateBookInformation(book: book)
    }
    
    func getTableOfContentIndices(for book: Book) -> [TableOfContentIndex] {
        do {
            return try bookRepo.fetchTableOfContentIndices(by: book.id)
        } catch {
            print("Failed to fetch table of contents for \(book.name): \(error)")
            return [TableOfContentIndex]()
        }
    }
    
    func getChapter(from book: Book, at index: Int) -> Chapter? {
        do {
            return try bookRepo.fetchChapter(from: book.id, at: index)
        } catch {
            print("Couldn't get chapter \(index) from the \(book.name): \(error)")
            return nil
        }
    }
    
    func updateCurrentChapter(for book: Book, to index: Int) {
        do {
            try bookRepo.updateCurrentChapter(by: book.id, chapter: index)
        } catch {
            print("Couldn't update the chapter to \(index) for \(book.name)")
        }
    }
    
    func updateProgressOnCurrentChapter(from book: Book, to updatedProgress: Int) {
        bookRepo.updateChapterProgress(from: book.id, at: book.currentChapter, to: updatedProgress)
    }
    
    func getProgressOnCurrentChapter(from book: Book) -> Int {
        return bookRepo.fetchCurrentChaptersProgress(from: book.id, at: book.currentChapter)
    }
    
    func updateLastOpenedDate(for book: Book) {
        bookRepo.updateLastOpenedDate(for: book.id)
    }
}
