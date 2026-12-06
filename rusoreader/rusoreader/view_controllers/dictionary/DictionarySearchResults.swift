import UIKit

final class DictionarySearchResults: UITableViewController {
    private var results = [DictionaryResult]()
    private var resultPositionToUpdateIcon: Int?
    
    var onResultTapped: ((Int) -> Void)?
    
    init() {
        super.init(style: .plain)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(DictionaryResultCellView.self, forCellReuseIdentifier: DictionaryResultCellView.reuseIdentifier)
        view.translatesAutoresizingMaskIntoConstraints = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        // When returning from a word details view, update the dictionary icon to show that the word has been added
        guard let resultPositionToUpdateIcon else { return }
        results[resultPositionToUpdateIcon].isInDictionary = true
        tableView.reloadData()
    }
    
    /// Updates the table view with the DictionaryResults
    /// - Parameter results: The new results group based on the user's search
    func setResults(_ results: [DictionaryResult]) {
        self.resultPositionToUpdateIcon = nil
        self.results = results
        tableView.reloadData()
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return results.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if results.count > indexPath.row {
            let result = results[indexPath.row]
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "DictionaryResult") as? DictionaryResultCellView else { return UITableViewCell() }
            
            cell.configure(russian: result.russian, translation: result.englishTranslation, isAddedToDictionary: result.isInDictionary)
            
            return cell
        }
        
        return UITableViewCell()
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onResultTapped?(results[indexPath.row].id)
        resultPositionToUpdateIcon = indexPath.row
    }
}
