import UIKit

class UserTypedExerciseViewController: ExerciseViewController, UITextFieldDelegate {
    private(set) var answerField: AnswerTextFieldView
    
    init(
        banner: ExerciseBanner,
        answerField: AnswerTextFieldView,
        submitButton: SubmitButton? = nil,
        completionBanner: ExerciseCompletionBanner? = nil
    ) {
        self.answerField = answerField
        super.init(banner: banner, submitButton: submitButton, completionBanner: completionBanner)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func setup() {
        super.setup()
        
        view.backgroundColor = .systemBackground
        answerField.delegate = self
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    
    // Handles when the user hits the return key on the keyboard
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        onKeyboardClosed()
        textField.resignFirstResponder()  // dismiss keyboard
        return true
    }
    
    func enableSubmitOnInput() {
        guard let submitButton else { return }
        guard let inputText = answerField.cleanedText else { return }
        
        if inputText.count > 0 {
            submitButton.enable()
        } else {
            submitButton.disable()
        }
    }
    
    open func onKeyboardClosed() {}
    
    @objc func dismissKeyboard() {
        //Causes the view (or one of its embedded text fields) to resign the first responder status.
        view.endEditing(true)
    }
}
