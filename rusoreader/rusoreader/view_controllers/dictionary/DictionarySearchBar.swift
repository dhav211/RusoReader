import UIKit

final class DictionarySearchBar: UIStackView, UITextFieldDelegate {
    private let title = UILabel()
    private let searchBar = UITextField()
    
    var onTextEntered: (() -> Void)?
    
    var text: String {
        return searchBar.text ?? ""
    }
    
    init() {
        super.init(frame: .zero)
        setup()
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        title.text = "Dictionary Search"
        title.font = UIFont.preferredFont(forTextStyle: .title2)
        title.textAlignment = .center
        addArrangedSubview(title)
        
        searchBar.borderStyle = .roundedRect
        searchBar.delegate = self
        
        addArrangedSubview(searchBar)
        
        distribution = .fill
        axis = .vertical
        spacing = 4
        translatesAutoresizingMaskIntoConstraints = false
    }
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        onTextEntered?()
    }
}
