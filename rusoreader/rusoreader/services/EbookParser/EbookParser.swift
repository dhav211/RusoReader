import Foundation

protocol EbookParser {
    func parse(from data: Data) async throws -> ParsedBook
}
