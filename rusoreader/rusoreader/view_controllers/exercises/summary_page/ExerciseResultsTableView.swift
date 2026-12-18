import UIKit

final class ExerciseResultsTableView: UITableViewController {
    private let results: [ExerciseResult]
    
    init(results: [ExerciseResult]) {
        self.results = results
        super.init(style: .plain)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(DictionaryResultCellView.self, forCellReuseIdentifier: DictionaryResultCellView.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        view.translatesAutoresizingMaskIntoConstraints = false
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return results.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        if results.count > indexPath.row {
//            let result = results[indexPath.row]
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "DictionaryResult") as? DictionaryResultCellView else { return UITableViewCell() }
//            
//            cell.configure(russian: result.russian, translation: result.englishTranslation, isAddedToDictionary: result.isInDictionary)
//            
//            return cell
//        }
        
        return UITableViewCell()
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // it's possible we don't need to handle any clicks
    }
}
