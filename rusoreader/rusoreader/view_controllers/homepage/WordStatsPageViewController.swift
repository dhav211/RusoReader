import UIKit

final class WordStatsPageViewController: UIPageViewController, UIPageViewControllerDataSource {
    var statPages = [WordStatsViewController]()
    var index = 0
    
    init() {
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal)
        setup()
        dataSource = self
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false

        // changes the colors of the page navigation dots
        UIPageControl.appearance(whenContainedInInstancesOf: [WordStatsPageViewController.self]).pageIndicatorTintColor = .systemGray2
    }
    
    /// Set the pages based upon the WordStatContainer
    /// - Parameter wordStatContainer: A collection of word arrays obtained from the user's dictionary
    func configure(wordStatContainer: WordStatsContainer) {
        statPages = [
            createWordStatsViewController(title: "Recently Discovered", words: wordStatContainer.recentlyDiscovered),
            createWordStatsViewController(title: "Recently Practiced", words: wordStatContainer.recentlyExercised),
            createWordStatsViewController(title: "Weakest Words", words: wordStatContainer.weakWords)
        ]
        
        if let firstPage = statPages.first {
            setViewControllers([firstPage], direction: .forward, animated: false)
        }
    }
    
    private func createWordStatsViewController(title: String, words: [Word]) -> WordStatsViewController {
        let wordStatViewController = WordStatsViewController()
        let stats = words.map { word in
            return WordStat(id: word.id, russian: word.bare, translation: word.firstTranslation)
        }
        
        wordStatViewController.configure(titleText: title, stats: stats)
        
        return wordStatViewController
    }
    
    // MARK: Page navigation methods
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let viewController = viewController as? WordStatsViewController else { return nil }

        if let i = statPages.firstIndex(of: viewController) {
             if i > 0 {
                 index -= 1
                 return statPages[i - 1]
             } else {
                 return nil
             }
         }

         return nil
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let viewController = viewController as? WordStatsViewController else { return nil }

        if let i = statPages.firstIndex(of: viewController) {
            if i < statPages.count - 1 {
                 index += 1
                 return statPages[i + 1]
             } else {
                 return nil
             }
         }

         return nil
    }
    
    // MARK: Navigation dot managment functions
    func presentationCount(for pageViewController: UIPageViewController) -> Int {
        statPages.count
    }
    
    func presentationIndex(for pageViewController: UIPageViewController) -> Int {
        return index
    }
}
