import UIKit

protocol HomepageDelegate : AnyObject {
    func onOpenReviewWordsTapped()
    func onOpenSettingsTapped()
    func onOpenLibraryTapped()
    func onDictionaryTapped()
}

class HomePageController: UIViewController, UIDocumentPickerDelegate {
    private let continueReading = ContinueReadingView()
    private let wordStats = WordStatsPageViewController()
    private let viewModel: HomePageViewModel
    private let exerciseButton = ExerciseBarButton()
    
    weak var delegate: HomepageDelegate?
    
    init(viewModel: HomePageViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        view.addSubview(continueReading)
        
        addChild(wordStats)
        view.addSubview(wordStats.view)
        wordStats.didMove(toParent: self)
        
        Task {
            wordStats.configure(wordStatContainer: await viewModel.getWordStatsContainer())
        }
        
        // TODO Add a width to this, which should be 10% smaller than the width of the screen
        // The thing is we will have stats under the continue reading book but in landscape mode they will be the right
        
        NSLayoutConstraint.activate([
            continueReading.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            continueReading.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            continueReading.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            wordStats.view.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            wordStats.view.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            wordStats.view.topAnchor.constraint(equalTo: continueReading.bottomAnchor, constant: 16),
            wordStats.view.heightAnchor.constraint(equalToConstant: 275),
            wordStats.view.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
        
        exerciseButton.onButtonClicked = { [weak self] in self?.openExercise() }
        
        toolbarItems = [
            UIBarButtonItem(image: UIImage(systemName: "books.vertical"), style: .plain, target: self, action: #selector(openLibrary)),
            exerciseButton,
            UIBarButtonItem(image: UIImage(systemName: "gearshape"), style: .plain, target: self, action: #selector(openSettings)),
            UIBarButtonItem(image: UIImage(systemName: "character.magnify"), style: .plain, target: self, action: #selector(openDictionary))
        ]
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(false)
        navigationController?.setToolbarHidden(false, animated: true)
        navigationController?.hidesBarsOnSwipe = false

        // Set the continue reading views book to the last read book, this may have change when coming back from the library
        guard let book = viewModel.lastOpenedBook else { return }
        continueReading.setBook(book)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(false)

        exerciseButton.enableNoftifactionBadge(viewModel.hasOverdueExercises)
    }

    func setContinueReadingDelegate(appCoordinator: AppCoordinator) {
        continueReading.delegate = appCoordinator
    }
    
    @objc func openLibrary() {
        delegate?.onOpenLibraryTapped()
    }
    
    @objc func openExercise() {
        delegate?.onOpenReviewWordsTapped()
    }
    
    @objc func openSettings() {
        delegate?.onOpenSettingsTapped()
    }
    
    @objc func openDictionary() {
        delegate?.onDictionaryTapped()
    }
}
