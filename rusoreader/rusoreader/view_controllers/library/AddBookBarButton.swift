import UIKit
import UniformTypeIdentifiers
import ZIPFoundation

final class AddBookBarButton: UIBarButtonItem, UIDocumentPickerDelegate {
    
    private let bookService: BookService
    weak var presentingViewController: UIViewController?
    var loadBookTask : Task<Void, Never>?
    private var presentTask: Task<Void, Never>?
    private var isLoadingBook = false
    var onBooksAdded: ((Book) -> Void)?
    
    init(bookService: BookService) {
        self.bookService = bookService
        super.init()
        title = "Add Book"
        target = self
        action = #selector(onTapped)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        // The system can invoke this delegate method twice for a single pick when opening a zip
        // whose sole contents match one of the other allowed content types (e.g. a zip containing
        // an epub): once for the zip itself, and again after it auto-decompresses the inner file.
        guard !isLoadingBook else { return }
        isLoadingBook = true

        var bookLoadingView: BookLoadingViewController? = nil
        
        // Although this will likely never be hit as books are parsed nearly instantly, but if the parsing is taking longer than half a second a modal will cover the screen letting the user know that the book is parsing. The user will have the opition to cancel the parsing.
        presentTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            bookLoadingView = BookLoadingViewController()
            bookLoadingView?.onCancelled = { self?.loadBookTask?.cancel() }
            bookLoadingView?.modalPresentationStyle = .overFullScreen

            guard let bookLoadingView else { return }
            self?.presentingViewController?.present(bookLoadingView, animated: true)
        }
        
        let onCancelBookLoadingView = { [weak self] in
            await MainActor.run {
                self?.presentTask?.cancel()
                bookLoadingView?.dismiss(animated: true)
            }
        }
        
        // Let the book parse in the back ground so it won't hang the UI
        loadBookTask = Task { [weak self] in
            defer { self?.isLoadingBook = false }
            do {
                guard let url = urls.first else { return }

                guard let createdBook = try await self?.bookService.parseBook(from: url), !Task.isCancelled else {
                    await onCancelBookLoadingView()

                    return
                }
                self?.onBooksAdded?(createdBook)
            } catch BookServiceError.bookAlreadyAdded(let bookTitle) {
                self?.presentErrorAlert(message: "\(bookTitle) is already added")
            } catch BookServiceError.unzippingError(let errorMessage) {
                self?.presentErrorAlert(message: errorMessage)
            } catch {
                print("Failed to parse book: \(error)")
                self?.presentErrorAlert(message: "Failed to add book")
            }

            await onCancelBookLoadingView()
        }
    }
    
    private func presentErrorAlert(message: String) {
        guard let presentingViewController = presentingViewController else { return }
        let alert = UIAlertController.error(message: message)
        presentingViewController.present(alert, animated: true)
    }
    
    @objc private func onTapped() {
        let fb2Type = UTType("com.yourapp.fb2")
            ?? UTType(filenameExtension: "fb2")
            ?? .data
        
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.epub, fb2Type, .zip])
        picker.delegate = self
        picker.allowsMultipleSelection = false
        presentingViewController?.present(picker, animated: true)
    }
}
