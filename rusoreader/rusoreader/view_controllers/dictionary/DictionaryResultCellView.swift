import UIKit

final class DictionaryResultCellView: UITableViewCell {
    static let reuseIdentifier = "DictionaryResult"
    
    private let russianText = UILabel()
    private let englishTranslation = UILabel()
    private let addedToDictionaryImage = UIImageView()
    
    private enum DictionaryIcon: String {
        case added = "character.book.closed.fill"
        case notAdded = "character.book.closed"
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        addedToDictionaryImage.translatesAutoresizingMaskIntoConstraints = false
        let imageSize: CGFloat = 24
        addSubview(addedToDictionaryImage)
        
        let textStack = UIStackView()
        textStack.translatesAutoresizingMaskIntoConstraints = false
        textStack.axis = .vertical
        textStack.spacing = 4
        addSubview(textStack)
        textStack.addArrangedSubview(russianText)
        textStack.addArrangedSubview(englishTranslation)
        
        russianText.font = UIFont.preferredFont(forTextStyle: .title2)
        englishTranslation.font = UIFont.preferredFont(forTextStyle: .subheadline)
        
        englishTranslation.numberOfLines = 0
        englishTranslation.lineBreakMode = .byTruncatingTail
        
        NSLayoutConstraint.activate([
            addedToDictionaryImage.widthAnchor.constraint(equalToConstant: imageSize),
            addedToDictionaryImage.heightAnchor.constraint(equalToConstant: imageSize),
            addedToDictionaryImage.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            addedToDictionaryImage.centerYAnchor.constraint(equalTo: centerYAnchor),
            textStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            textStack.trailingAnchor.constraint(equalTo: addedToDictionaryImage.leadingAnchor, constant: -8),
            textStack.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            textStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
    }
    
    func configure(russian: String, translation: String, isAddedToDictionary: Bool) {
        russianText.text = russian
        englishTranslation.text = translation
        setIsAddedToDictionary(isAddedToDictionary)
    }
    
    func setIsAddedToDictionary(_ isAdded: Bool) {
        addedToDictionaryImage.image = UIImage(
            systemName: isAdded ? DictionaryIcon.added.rawValue : DictionaryIcon.notAdded.rawValue
        )
    }
}
