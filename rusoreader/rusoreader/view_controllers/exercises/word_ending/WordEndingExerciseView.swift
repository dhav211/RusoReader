import UIKit
class WordEndingExerciseView : UserTypedExerciseViewController, TypedAnswerSubmittableExercise {
    private let viewModel: WordEndingExerciseViewModel
    
    var gradableAnswer: any GradableTypedAnswer { viewModel }
    
    init(viewModel: WordEndingExerciseViewModel) {
        self.viewModel = viewModel

        super.init(
            banner: ExerciseBanner(text: "Write the word in the correct ending"),
            answerField: AnswerTextFieldView.Builder()
                .setWidth(min((UIScreen.main.bounds.width) * 0.75, 300))
                .setToRoundedStyle()
                .setTranslatesAutoresizingMaskIntoConstraintsToFalse()
                .build(),
            submitButton: SubmitButton(),
            completionBanner: ExerciseCompletionBanner()
        )

        answerField.setOnEdited { [weak self] in self?.didEditInputField() }

        if let submitButton = self.submitButton {
            submitButton.setClickHandler { [weak self] in
                self?.onSubmit()
            }
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
    }
    
    override func setup() {
        super.setup()
        
        let informationStack = WordEndingInformationView(accentedWord: viewModel.accentedBaseFormText, wordFormText: viewModel.formText)
        exerciseArea.addSubview(informationStack)
        exerciseArea.addSubview(answerField)
        
        NSLayoutConstraint.activate([
            informationStack.topAnchor.constraint(equalTo: exerciseArea.topAnchor, constant: 8),
            informationStack.centerXAnchor.constraint(equalTo: exerciseArea.centerXAnchor),
            answerField.centerYAnchor.constraint(equalTo: exerciseArea.centerYAnchor),
            answerField.centerXAnchor.constraint(equalTo: exerciseArea.centerXAnchor),
        ])
    }

    // When the user edits the answer field, this will enable and disable the submit button depending on if there is any text in the answer field
    private func didEditInputField() {
        enableSubmitOnInput()
    }
    
    override func createFeedback() -> ExerciseAnswerComparasion? {
        guard let userAnswer = answerField.cleanedText else { return nil }
        
        let highlighted = NSAttributedString.highlightedAnswers(toHightlight: userAnswer, toCompare: viewModel.wordFormBare)
        
        return ExerciseAnswerComparasion(userAnswer: highlighted[0], actualAnswer: highlighted[1])
    }
}
