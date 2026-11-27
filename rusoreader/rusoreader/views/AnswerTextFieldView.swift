import UIKit

final class AnswerTextFieldView: UITextField {
    private var onEdited: (() -> Void)? = nil
    
    init() {
        super.init(frame: .zero)

        textColor = .label
        addTarget(self, action: #selector(didEditInputField), for: .editingChanged)
        addTarget(self, action: #selector(didTap), for: .touchUpInside)
        
        autocorrectionType = .no
        autocapitalizationType = .none
        spellCheckingType = .no
        smartQuotesType = .no
        smartDashesType = .no
        smartInsertDeleteType = .no
        returnKeyType = .done
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    var cleanedText: String? {
        return text?.lowercased().trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "ё", with: "е")
    }
    
    @objc private func didTap() {
        print("tapped!")
    }

    @objc private func didEditInputField() {
        onEdited?()
    }

    func setOnEdited(_ onEdited: @escaping () -> Void) {
        self.onEdited = onEdited
    }
    
    final class Builder {
        private var answerField = AnswerTextFieldView()
        
        @discardableResult
        func setWidth(_ width: CGFloat) -> Self {
            NSLayoutConstraint.activate([
                answerField.widthAnchor.constraint(equalToConstant: width)
            ])
            
            return self
        }
        
        @discardableResult
        func setToRoundedStyle() -> Self {
            answerField.borderStyle = .roundedRect
            answerField.backgroundColor = .secondarySystemBackground
            
            return self
        }
        
        @discardableResult
        func setTranslatesAutoresizingMaskIntoConstraintsToFalse() -> Self {
            answerField.translatesAutoresizingMaskIntoConstraints = false
            
            return self
        }
        
        @discardableResult
        func setFont(_ font: UIFont) -> Self {
            answerField.font = font
            
            return self
        }
        
        func build() -> AnswerTextFieldView {
            return answerField
        }
    }
}
