import UIKit

final class MasteryBarView: UIStackView {
    private let barHeight: CGFloat = 32
    private let barWidth: CGFloat = 8
    private let barSpacing: CGFloat = 4
    private let numberOfBars = 10
    
    init() {
        super.init(frame: .zero)
        
        setup()
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        axis = .horizontal
        distribution = .equalSpacing
        spacing = barSpacing
        
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: CGFloat(barHeight)),
            widthAnchor.constraint(equalToConstant: (barWidth + barSpacing)  * CGFloat(numberOfBars) - barSpacing)
        ])
    }
    
    func configure(masteryLevel: Int) {
        let color: UIColor = {
            if masteryLevel < 4 {
                return .systemRed
            } else if masteryLevel >= 4 && masteryLevel < 7 {
                return .systemYellow
            } else {
                return .systemBlue
            }
        }()
        
        for i in 0..<numberOfBars {
            let barView = UIView()
            addArrangedSubview(barView)
            barView.backgroundColor = i < masteryLevel ? color : .systemGray
            barView.layer.cornerRadius = 2
            
            NSLayoutConstraint.activate([
                barView.widthAnchor.constraint(equalToConstant: barWidth),
                barView.heightAnchor.constraint(equalToConstant: barHeight)
            ])
        }
    }
}
