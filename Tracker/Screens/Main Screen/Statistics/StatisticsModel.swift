import Foundation

final class StatisticsModel {
    
    // MARK: - Binding
    var onDataDidUpdate: (() -> Void)?
    
    // MARK: - Dependencies
    private let dataProvider: TrackersDataProviderProtocol
    
    // MARK: - Data
    private var categories = [TrackerCategory]()
    private var completedTrackers = [TrackerRecord]()
    
    // MARK: - Initialization
    init(
        dataProvider: TrackersDataProviderProtocol
    ) {
        self.dataProvider = dataProvider
        self.dataProvider.delegate = self
    }
    
    // MARK: - Public Methods
    func makeStatistics() -> Statistics {
        categories = dataProvider.categories
        completedTrackers = dataProvider.completedTrackers
        
        return Statistics(
            bestPeriod: makeBestPeriod(),
            perfectDays: makePerfectDays(),
            completedTrackers: makeCompletedTrackersCount(),
            averageValue: makeAverageValue()
        )
    }
    
    // MARK: - Private Methods
    // Общее количество TrackerRecord за всё время.
    private func makeCompletedTrackersCount() -> Int {
        completedTrackers.count
    }
    
    // Среднее количество выполненных трекеров за день, считая только дни, где были выполнения.
    // Используем стандартное округление.
    private func makeAverageValue() -> Int {
        let daysCount = makeCompletedDates().count
        let total = completedTrackers.count
        
        guard daysCount != 0 else {
            return 0
        }
        
        let averageValue = Double(total) / Double(daysCount)
        
        return Int(averageValue.rounded())
    }
    
    // Дни, когда выполнены все регулярные трекеры, запланированные на этот день недели.
    // Не учитываем нерегулярные события.
    private func makePerfectDays() -> Int {
        let completedDates = makeCompletedDates()
        let trackers = makeTrackers()
        let completedTrackerIDsByDate = makeCompletedTrackerIDsByDate()
        
        return completedDates.filter { date in
            let weekday = Weekday.convertToWeekday(date)
            let scheduledTrackerIDs = makeScheduledTrackerIDs(
                from: trackers,
                weekday: weekday
            )
            
            guard !scheduledTrackerIDs.isEmpty else {
                return false
            }
            
            let completedTrackerIDs = completedTrackerIDsByDate[date] ?? []
            
            return scheduledTrackerIDs.allSatisfy {
                completedTrackerIDs.contains($0)
            }
        }.count
    }
    
    // Самый длинный непрерывный стрик выполнения среди всех трекеров.
    // Для каждого трекера считаем максимальную непрерывную цепочку выполнений
    // только в те дни, когда он был запланирован,
    // а потом берём максимум среди всех трекеров.
    private func makeBestPeriod() -> Int {
        let completedDatesByTrackerID = makeCompletedDatesByTrackerID()
        let trackers = makeTrackers()
        
        var maxStreak = 0
        
        trackers.forEach { tracker in
            guard let trackerCompletedDates = completedDatesByTrackerID[tracker.id] else {
                return
            }
            
            let trackerBestPeriod = makeBestPeriod(
                for: tracker,
                completedDates: trackerCompletedDates
            )
            
            maxStreak = max(maxStreak, trackerBestPeriod)
        }
        
        return maxStreak
    }
    
    // MARK: - Helpers
    private func makeTrackers() -> [Tracker] {
        categories.flatMap { $0.trackers }
    }
    
    private func makeCompletedDates() -> Set<Date> {
        Set(
            completedTrackers.map {
                Calendar.current.startOfDay(for: $0.date)
            }
        )
    }

    private func makeCompletedTrackerIDsByDate() -> [Date: Set<UUID>] {
        let completedTrackersByDate = Dictionary(
            grouping: completedTrackers,
            by: {
                Calendar.current.startOfDay(for: $0.date)
            }
        )
        
        return completedTrackersByDate.mapValues { trackerRecords in
            Set(trackerRecords.map { $0.trackerID })
        }
    }
    
    private func makeCompletedDatesByTrackerID() -> [UUID: [Date]] {
        let completedTrackersByID = Dictionary(
            grouping: completedTrackers,
            by: { $0.trackerID }
        )
        
        return completedTrackersByID.mapValues { trackerRecords in
            Array(
                Set(
                    trackerRecords.map {
                        Calendar.current.startOfDay(for: $0.date)
                    }
                )
            ).sorted()
        }
    }
    
    private func makeScheduledTrackerIDs(
        from trackers: [Tracker],
        weekday: Weekday
    ) -> Set<UUID> {
        Set(
            trackers
                .filter {
                    !$0.schedule.isEmpty && $0.schedule.contains(weekday)
                }
                .map { $0.id }
        )
    }
    
    private func makeBestPeriod(
        for tracker: Tracker,
        completedDates: [Date]
    ) -> Int {
        let sortedCompletedDates = Array(
            Set(
                completedDates.map {
                    Calendar.current.startOfDay(for: $0)
                }
            )
        ).sorted()
        
        guard !sortedCompletedDates.isEmpty else {
            return 0
        }
        
        guard !tracker.schedule.isEmpty else {
            return 1
        }
        
        var currentStreak = 1
        var maxStreak = 1
        
        for index in 1..<sortedCompletedDates.count {
            let previousDate = sortedCompletedDates[index - 1]
            let currentDate = sortedCompletedDates[index]
            
            guard let nextScheduledDate = makeNextScheduledDate(
                after: previousDate,
                schedule: tracker.schedule
            ) else {
                currentStreak = 1
                continue
            }
            
            if currentDate == nextScheduledDate {
                currentStreak += 1
            } else {
                currentStreak = 1
            }
            
            maxStreak = max(maxStreak, currentStreak)
        }
        
        return maxStreak
    }
    
    private func makeNextScheduledDate(
        after date: Date,
        schedule: Set<Weekday>
    ) -> Date? {
        guard !schedule.isEmpty else {
            return nil
        }
        
        for dayOffset in 1...7 {
            guard let nextDate = Calendar.current.date(
                byAdding: .day,
                value: dayOffset,
                to: date
            ) else {
                continue
            }
            
            let startOfDayDate = Calendar.current.startOfDay(for: nextDate)
            let weekday = Weekday.convertToWeekday(startOfDayDate)
            
            if schedule.contains(weekday) {
                return startOfDayDate
            }
        }
        
        return nil
    }
}

// MARK: - TrackersDataProviderDelegateProtocol
extension StatisticsModel: TrackersDataProviderDelegateProtocol {
    
    func categoriesDidUpdate() {
        onDataDidUpdate?()
    }
    
    func completedTrackersDidUpdate() {
        onDataDidUpdate?()
    }
}
