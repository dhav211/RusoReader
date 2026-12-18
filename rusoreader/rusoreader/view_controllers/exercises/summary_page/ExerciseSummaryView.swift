import UIKit

class ExerciseSummaryView: UIViewController {
    private let resultsTableView = UITableView()
    private let scoreLabel = UILabel()
    private let scorePhrase = UILabel() // This will say Good job, too bad, etc
    
    private var results = [ExerciseSummary]()
    
    private var correctAnswers: Int {
        return self.results.filter({ $0.isCorrect}).count
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
    }
    
    private func setup() {
        let scoreAnnouncementStack = UIStackView(arrangedSubviews: [scoreLabel, scorePhrase])
        scoreAnnouncementStack.axis = .vertical
        scoreAnnouncementStack.alignment = .center
        scoreAnnouncementStack.spacing = 4
        
        scoreAnnouncementStack.translatesAutoresizingMaskIntoConstraints = false
        resultsTableView.translatesAutoresizingMaskIntoConstraints = false

        resultsTableView.dataSource = self
        resultsTableView.register(ExceriseResultCellView.self, forCellReuseIdentifier: ExceriseResultCellView.reuseIdentifier)

        view.addSubview(scoreAnnouncementStack)
        view.addSubview(resultsTableView)
        
        NSLayoutConstraint.activate([
            scoreAnnouncementStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            scoreAnnouncementStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scoreAnnouncementStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            
            resultsTableView.topAnchor.constraint(equalTo: scoreAnnouncementStack.bottomAnchor, constant: 16),
            resultsTableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            resultsTableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            resultsTableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
        ])
    }
    
    func configure(_ results: [ExerciseSummary]) {
        self.results = results
        scoreLabel.text = "\(correctAnswers) / \(self.results.count)"
        scorePhrase.text = getScorePhrase()
        resultsTableView.reloadData()
    }
    
    private func getScorePhrase() -> String {
        let scorePercent: Double = Double(correctAnswers) / Double(results.count) * 10
        
        let phrases = [
            ["Excellent", "Incredible", "Perfect"],
            ["Good work", "Not bad", "You got it"],
            ["Too bad", "Better luck next time", "Oh well"]
        ]
        
        if scorePercent >= 9.0 {
            guard let phrase = phrases[0].randomElement() else { return "" }
            return phrase
        } else if scorePercent < 9.0 && scorePercent >= 6.0 {
            guard let phrase = phrases[1].randomElement() else { return "" }
            return phrase
        } else {
            guard let phrase = phrases[2].randomElement() else { return "" }
            return phrase
        }
    }
}

extension ExerciseSummaryView: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        results.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if results.count > indexPath.row {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "ExerciseResult") as? ExceriseResultCellView else { return UITableViewCell()}
            let resultInfo = results[indexPath.row]
            cell.configure(wordText: resultInfo.word, wasCorrect: resultInfo.isCorrect, answerComparasion: resultInfo.answerComparsion, score: resultInfo.score)
            return cell
        }
        
        return UITableViewCell()
    }
}
