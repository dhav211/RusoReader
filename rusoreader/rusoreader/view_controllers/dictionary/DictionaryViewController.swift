import UIKit

final class DictionaryViewController: UIViewController {
    private let viewModel: DictionaryViewModel
    
    private let searchBar = DictionarySearchBar()
    private let resultsTable = DictionarySearchResults()
    
    private var fetchSearchResultsTask: Task<Void, Never>?
    
    init(viewModel: DictionaryViewModel) {
        self.viewModel = viewModel
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        fetchSearchResultsTask?.cancel()
    }
    
    override func viewDidLoad() {
        view.backgroundColor = .systemBackground
        
        let recentsButtons = UIBarButtonItem()
        recentsButtons.title = "Recent"
        navigationItem.rightBarButtonItem = recentsButtons
        
        searchBar.onTextEntered = { [weak self] in  self?.onSearchBarUpdated() }
        view.addSubview(searchBar)
        
        resultsTable.onResultTapped = { [weak self] (wordId: Int) in self?.openWordDetailsPage(wordId)}
        addChild(resultsTable)
        view.addSubview(resultsTable.view)
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            resultsTable.view.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            resultsTable.view.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            resultsTable.view.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            resultsTable.view.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant:  -8)
        ])
    }
    
    private func onSearchBarUpdated() {
        fetchSearchResultsTask?.cancel()
        
        fetchSearchResultsTask = Task { [weak self] in
            guard let searchText = self?.searchBar.text else { return }
            guard let results = await self?.viewModel.fetchResults(with: searchText) else { return }
            
            self?.resultsTable.setResults(results)
        }
    }
    
    private func openWordDetailsPage(_ wordId: Int) {
        fetchSearchResultsTask?.cancel()
        let wordDetails = viewModel.createWordDetailsView(from: wordId)
        navigationController?.pushViewController(wordDetails, animated: true)
    }
}
