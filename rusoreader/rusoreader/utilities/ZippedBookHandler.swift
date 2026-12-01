import ZIPFoundation
import Foundation

final class ZippedBookHandler {
    enum ZippedBookError: Error {
        case noBook
        case moreThanOneBook
        case failureToUnzip
    }
    
    /// Checks the contents of a zip file to see if it contains only one epub or fb2, and no other unsupported formats
    /// - Parameter url: Path to the zip file that is being checked
    public func checkFile(_ url: URL) throws {
        guard url.startAccessingSecurityScopedResource() else {
            throw ZippedBookError.failureToUnzip
        }
        defer { url.stopAccessingSecurityScopedResource() }

        do {
            let archive = try Archive(url: url, accessMode: .read)

            // Find .fb2/.epub entries (skip directories and macOS metadata entries)
            let entries = archive.filter {
                $0.type == .file && !isMacOSMetadataEntry($0.path) && ($0.path.lowercased().hasSuffix(".fb2") || $0.path.lowercased().hasSuffix(".epub"))
            }

            if entries.isEmpty { throw ZippedBookError.noBook }
            if entries.count > 1 { throw ZippedBookError.moreThanOneBook }
        } catch let error as ZippedBookError {
            throw error
        } catch {
            throw ZippedBookError.failureToUnzip
        }
    }
    
    /// Extracts the book data from a zip file
    /// - Parameter url: The path to the zip file
    /// - Returns: An ExtractedBookData will contain the data to add the book to the DB and the format the book is in
    func extract(from url: URL) throws -> ExtractedBookData {
        guard url.startAccessingSecurityScopedResource() else {
            throw ZippedBookError.failureToUnzip
        }
        defer { url.stopAccessingSecurityScopedResource() }

        let archive = try Archive(url: url, accessMode: .read)

        let entries = archive.filter {
            $0.type == .file && !isMacOSMetadataEntry($0.path) && ($0.path.lowercased().hasSuffix(".fb2") || $0.path.lowercased().hasSuffix(".epub"))
        }
        
        guard let entry = entries.first else {
            throw ZippedBookError.noBook
        }
        
        let ebookType: EbookType = {
            if entry.path.lowercased().hasSuffix(".epub") {
                return .epub
            } else {
                return .fb2
            }
        }()

        var data = Data()
        _ = try archive.extract(entry) { chunk in
            data.append(chunk)
        }

        return ExtractedBookData(data: data, bookType: ebookType)
    }

    // macOS's Compress command adds AppleDouble resource-fork entries (e.g. "__MACOSX/._book.epub")
    // alongside the real file; these must be excluded or they get double-counted as separate books.
    private func isMacOSMetadataEntry(_ path: String) -> Bool {
        return path.hasPrefix("__MACOSX/") || (path as NSString).lastPathComponent.hasPrefix("._")
    }
}
