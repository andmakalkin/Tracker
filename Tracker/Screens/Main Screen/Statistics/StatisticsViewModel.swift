import Foundation
import RswiftResources

final class StatisticsViewModel {
    
    // MARK: - Binding
    var onStatisticsStateChange: Binding<[StatisticsCard]>?
    var onEmptyStateChange: Binding<Bool>?
    
    // MARK: - Dependencies
    private let model: StatisticsModel
    private lazy var numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = .autoupdatingCurrent
        formatter.maximumFractionDigits = 0
        return formatter
    }()
    
    // MARK: - Initialization
    init(model: StatisticsModel) {
        self.model = model
        self.model.onDataDidUpdate = { [weak self] in
            self?.loadData()
        }
    }
    
    // MARK: - Public Methods
    func loadData() {
        let statistics = model.makeStatistics()
        
        guard !statistics.isEmpty else {
            onEmptyStateChange?(true)
            return
        }
        
        let statisticsCards = convertToStatisticsCards(statistics)
        
        onStatisticsStateChange?(statisticsCards)
        onEmptyStateChange?(false)
    }
    
    // MARK: - Helpers
    private func convertToStatisticsCards(_ statistics: Statistics) -> [StatisticsCard] {
        [
            StatisticsCard(
                counterText: makeLocalizedCounterText(statistics.bestPeriod),
                titleText: R.string.localizable.statisticsCardBestPeriodTitle()
            ),
            StatisticsCard(
                counterText: makeLocalizedCounterText(statistics.perfectDays),
                titleText: R.string.localizable.statisticsCardPerfectDaysTitle()
            ),
            StatisticsCard(
                counterText: makeLocalizedCounterText(statistics.completedTrackers),
                titleText: R.string.localizable.statisticsCardCompletedTrackersTitle()
            ),
            StatisticsCard(
                counterText: makeLocalizedCounterText(statistics.averageValue),
                titleText: R.string.localizable.statisticsCardAverageValueTitle()
            ),
        ]
    }
    
    private func makeLocalizedCounterText(_ value: Int) -> String {
        numberFormatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}
