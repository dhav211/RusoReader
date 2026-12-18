import UIKit

final class FillInTheBlankExerciseView: UserTypedExerciseViewController, TypedAnswerSubmittableExercise {
    private let viewModel: FillInTheBlankExerciseViewModel
    private let textView = UITextView()
    private let wordLabel = UILabel()
    private let font = UIFont.preferredFont(forTextStyle: .title2)
    
    var gradableAnswer: any GradableTypedAnswer { viewModel }
    
    init(viewModel: FillInTheBlankExerciseViewModel) {
        self.viewModel = viewModel
        
        super.init(
            banner: ExerciseBanner(text: "Fill in the blank with the correct word and ending"),
            answerField: AnswerTextFieldView.Builder()
                .setFont(font)
                .build(),
            submitButton: SubmitButton(),
            completionBanner: ExerciseCompletionBanner()
        )
        print(viewModel.wordRange)
        if let submitButton = self.submitButton {
            submitButton.setClickHandler { [weak self] in
                self?.onSubmit()
            }
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var textFieldRect: CGRect {
        var tfRect = CGRect()
        let glyphRange = textView.layoutManager.glyphRange(for: textView.textContainer)
        
        textView.layoutManager.enumerateLineFragments(forGlyphRange: glyphRange) { rect, usedRect, textContainer, lineGlyphRange, stop in
            let intersectionRange = NSIntersectionRange(self.viewModel.wordRange, self.textView.layoutManager.characterRange(forGlyphRange: lineGlyphRange, actualGlyphRange: nil))
            let origin = CGPoint(x: self.textView.textContainerInset.left,
                                 y: self.textView.textContainerInset.top)
            
            
            if intersectionRange.length > 0 {
                tfRect = self.textView.layoutManager.boundingRect(
                    forGlyphRange: self.textView.layoutManager.glyphRange(forCharacterRange: intersectionRange, actualCharacterRange: nil),
                    in: textContainer)
                .offsetBy(dx: origin.x, dy: origin.y - 1) // the minus one is so we can have our text field a pixel above the underline
            }
        }
        
        return tfRect
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: { _ in
            self.exerciseArea.layoutIfNeeded()
            self.answerField.frame = self.textFieldRect
        })
    }
    
    override func setup() {
        super.setup()
            
        setupTextView()
        
        exerciseArea.layoutIfNeeded()
        
        wordLabel.text = viewModel.word.bare
        wordLabel.font = font
        wordLabel.translatesAutoresizingMaskIntoConstraints = false
        exerciseArea.addSubview(wordLabel)
        
        let exerciseLayoutGuide = createExerciseLayoutGuide()
        
        NSLayoutConstraint.activate([
            wordLabel.centerXAnchor.constraint(equalTo: exerciseLayoutGuide.centerXAnchor),
            wordLabel.centerYAnchor.constraint(equalTo: exerciseLayoutGuide.centerYAnchor)
        ])
        
        answerField.frame = textFieldRect
        answerField.delegate = self
        answerField.setOnEdited { [weak self] in self?.didEditInputField() }
        
        textView.addSubview(answerField)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        view.backgroundColor = .systemBackground
    }
    
    private func createExerciseLayoutGuide() -> UILayoutGuide {
        let exerciseLayoutGuide = UILayoutGuide()
        view.addLayoutGuide(exerciseLayoutGuide)
        
        NSLayoutConstraint.activate([
            exerciseLayoutGuide.topAnchor.constraint(equalTo: textView.bottomAnchor, constant: 8),
            exerciseLayoutGuide.leadingAnchor.constraint(equalTo: exerciseArea.leadingAnchor),
            exerciseLayoutGuide.trailingAnchor.constraint(equalTo: exerciseArea.trailingAnchor),
        ])
        
        if let submitButton {
            exerciseLayoutGuide.bottomAnchor.constraint(equalTo: submitButton.topAnchor, constant: -16).isActive = true
        } else {
            exerciseLayoutGuide.bottomAnchor.constraint(equalTo: exerciseArea.bottomAnchor, constant: -16).isActive = true
        }
        
        return exerciseLayoutGuide
    }
    
    private func setupTextView() {
        textView.text = viewModel.sentenceWithBlank
        textView.textColor = .label
        textView.font = font
        textView.showsVerticalScrollIndicator = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.isEditable = false
        textView.isSelectable = false
        textView.isScrollEnabled = false
        
        exerciseArea.addSubview(textView)
        
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: exerciseArea.topAnchor, constant: 8),
            textView.leadingAnchor.constraint(equalTo: exerciseArea.leadingAnchor, constant: 8),
            textView.trailingAnchor.constraint(equalTo: exerciseArea.trailingAnchor, constant: -8),
        ])
    }

    // When the user edits the answer field, this will enable and disable the submit button depending on if there is any text in the answer field
    @objc private func didEditInputField() {
        guard let wordForm = viewModel.wordForm else { return }
        enableSubmitOnInput()
        
        guard let uncleanedText = answerField.text else { return }
        let maxAnswerLength = wordForm.bare.count + 3
        
        if uncleanedText.count > maxAnswerLength {
            
            let maxChars = uncleanedText[
                uncleanedText.index(uncleanedText.startIndex, offsetBy: 0)..<uncleanedText.index(uncleanedText.startIndex, offsetBy: maxAnswerLength)]
            
            answerField.text = String(maxChars)
        }
    }
    
    override func createFeedback() -> ExerciseAnswerComparasion? {
        guard let answerFieldText = answerField.text else { return nil }
        guard let wordForm = viewModel.wordForm?.bare else { return nil }
        let boldedAttributes: [NSAttributedString.Key : Any] = [
            .underlineStyle: NSUnderlineStyle.single.rawValue,
            .font: UIFont.boldSystemFont(ofSize: UIFont.systemFont(ofSize: UIFont.labelFontSize).pointSize)
        ]
        
        let userAnswer = viewModel.createSentenceWithUserAnswer(answerFieldText: answerFieldText)
        
        guard let highlightedUserAnswer = viewModel.createHighlightedWordInSentence(
            attributes: boldedAttributes,
            sentence: userAnswer,
            wordToHighlight: answerFieldText
        ), let highlightedActualAnswer = viewModel.createHighlightedWordInSentence(
            attributes: boldedAttributes,
            sentence: viewModel.sentence,
            wordToHighlight: wordForm
        ) else {
            return ExerciseAnswerComparasion(userAnswer: userAnswer, actualAnswer: viewModel.sentence)
        }
        
        return ExerciseAnswerComparasion(userAnswer: highlightedUserAnswer, actualAnswer: highlightedActualAnswer)
    }
}
