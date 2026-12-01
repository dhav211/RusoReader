import Foundation
import SwiftSoup

enum FB2ParsingError : Error {
    case fileNotExists(url: String)
    case failedToParse
    case notRussian
}

final class Fb2Parser: EbookParser {
    private struct FB2CoverImage {
        let fileType: String
        let data: Data?
    }

    func parse(from data: Data) async throws -> ParsedBook {
        guard let xmlString = String(data: data, encoding: .utf8) else {
            throw FB2ParsingError.failedToParse
        }

        let document = try SwiftSoup.parseXML(xmlString)

        let book = try getBookDetails(from: document)
        let chapters = try getChapters(from: document)

        return ParsedBook(book: book, chapters: chapters)
    }

    private func getBookDetails(from document: Document) throws -> BookDetails {
        let titleInfo = try document.select("title-info").first()

        let title = try titleInfo?.select("book-title").first()?.text() ?? ""
        let language = try titleInfo?.select("lang").first()?.text() ?? ""
        let uuid = try document.select("document-info").first()?.select("id").first()?.text() ?? ""

        var author = ""
        if let titleInfo {
            let names = try titleInfo.select("author").map { authorElement -> String in
                let firstName = try authorElement.select("first-name").first()?.text() ?? ""
                let lastName = try authorElement.select("last-name").first()?.text() ?? ""
                return "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
            }.filter { !$0.isEmpty }
            author = names.joined(separator: ", ")
        }

        var bookDetails = BookDetails(title: title, author: author, isbn: "", uuid: uuid, language: language)

        if let coverImage = try extractCoverImage(from: document) {
            bookDetails.coverImage = coverImage.data
            bookDetails.coverImageFileType = coverImage.fileType
        }

        return bookDetails
    }

    /// Finds the cover image referenced by the title page and pulls its data out of the matching <binary> element
    private func extractCoverImage(from document: Document) throws -> FB2CoverImage? {
        guard let coverpage = try document.select("coverpage").first() else { return nil }

        guard var imageName = try coverpage.select("image").first()?.attr("l:href"), !imageName.isEmpty else {
            return nil
        }

        // fb2 likes to prefix the referenced image id with a #, drop it for easier matching against the binary's id
        if imageName.hasPrefix("#") {
            imageName.removeFirst()
        }

        guard let binary = try document.select("binary").first(where: { try $0.attr("id") == imageName }) else {
            return nil
        }

        let fileType: String
        switch try binary.attr("content-type").lowercased() {
        case "image/jpeg", "image/jpg":
            fileType = "jpg"
        case "image/png":
            fileType = "png"
        case "image/gif":
            fileType = "gif"
        default:
            fileType = "bin"
        }

        let data = Data(base64Encoded: try binary.text(), options: .ignoreUnknownCharacters)
        return FB2CoverImage(fileType: fileType, data: data)
    }

    /// Builds the chapter list. The first <body> is treated as the main body and split into one chapter per
    /// top-level <section>; any further bodies (e.g. a "notes" or "comments" body) are collapsed into a single
    /// supplementary chapter each, matching the original behavior of ignoring section boundaries outside the main body.
    private func getChapters(from document: Document) throws -> [ChapterDetails] {
        let bodies = try document.select("body")
        var chapters = [ChapterDetails]()
        var chapterIndex = 0

        for (bodyIndex, body) in bodies.enumerated() {
            if bodyIndex == 0 {
                let sections = body.children().filter { $0.tagName() == "section" }
                for section in sections {
                    guard let chapter = try makeChapter(from: section, index: chapterIndex) else { continue }
                    chapters.append(chapter)
                    chapterIndex += 1
                }
            } else {
                let bodyName = try body.attr("name")
                guard let chapter = try makeChapter(from: body, index: chapterIndex, defaultChapterName: bodyName.capitalized) else { continue }
                chapters.append(chapter)
                chapterIndex += 1
            }
        }

        return chapters
    }

    /// Builds a chapter from a <section> (or, for supplementary bodies, a <body>) element. The element's own
    /// direct <title> becomes the chapter title; everything else is folded into the chapter's text.
    private func makeChapter(from element: Element, index: Int, defaultChapterName: String = "") throws -> ChapterDetails? {
        let paragraphs = try collectParagraphs(from: element)
        guard !paragraphs.isEmpty else { return nil }

        var title = "Chapter \(index)"
        if let titleElement = element.children().first(where: { $0.tagName() == "title" }) {
            // occasionally the chapter titles will be multiple lines long, join them into a single line separated by a dash
            let titleParagraphs = try titleElement.getElementsByTag("p").map { try $0.text() }.filter { !$0.isEmpty }
            if !titleParagraphs.isEmpty {
                title = titleParagraphs.joined(separator: " - ")
            }
        } else {
            return nil
        }

        return ChapterDetails(index: index, title: defaultChapterName.isEmpty ? title : defaultChapterName, text: paragraphs.joined(separator: "\n") + "\n")
    }

    /// Recursively walks an element's descendants collecting each <p>'s text. Element.text() reads a paragraph's
    /// full content regardless of how deeply inline tags like <strong> or <emphasis> are nested inside it, so there's
    /// no need to special-case them individually. <title> tags are skipped since they're handled separately above.
    private func collectParagraphs(from element: Element) throws -> [String] {
        var paragraphs = [String]()
        for child in element.children() {
            switch child.tagName() {
            case "title":
                continue
            case "p":
                let text = try child.text()
                if !text.isEmpty { paragraphs.append(text) }
            default:
                paragraphs.append(contentsOf: try collectParagraphs(from: child))
            }
        }
        return paragraphs
    }
}
