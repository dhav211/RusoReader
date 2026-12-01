import Foundation
import UIKit

final class ReadAlongHighlighter {
    private enum SelectionType {
        case word
        case sentence
    }
    
    private struct HighlightedAttribute {
        let key: NSAttributedString.Key
        let range: NSRange
        let selectionType: SelectionType
    }
    
    private var attributes = [HighlightedAttribute]()
    
    func highlightText(to text: NSMutableAttributedString, selectionRange: SelectionRange) {
        
        if !attributes.isEmpty { // remove all previously held attributes
            removeHighlights(from: text)
        }
        
        attributes.append(HighlightedAttribute(key: .backgroundColor, range: selectionRange.sentenceRange, selectionType: .sentence))
        attributes.append(HighlightedAttribute(key: .backgroundColor, range: selectionRange.wordRange, selectionType: .word))
        
        let sentenceColor = UIColor.systemYellow.withAlphaComponent(0.25)
        let wordColor = UIColor.systemYellow.withAlphaComponent(0.65)
        
        for attribute in attributes {
            text.addAttribute(
                .backgroundColor,
                value: attribute.selectionType == .sentence ? sentenceColor : wordColor,
                range: attribute.range
            )
        }
    }
    
    func removeHighlights(from text: NSMutableAttributedString) {
        for attribute in attributes {
            text.removeAttribute(attribute.key, range: attribute.range)
        }
        
        attributes.removeAll()
    }
    
    func clearAttributes() {
        attributes.removeAll()
    }
}
