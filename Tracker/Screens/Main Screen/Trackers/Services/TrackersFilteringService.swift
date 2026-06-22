import Foundation
import RswiftResources

final class TrackersFilteringService: TrackersFilteringServiceProtocol {
    
    // MARK: - Public Methods
    func makeFilteringResult(
        from categories: [TrackerCategory],
        completedTrackers: [TrackerRecord],
        selectedDate: Date,
        selectedFilter: TrackerFilter,
        searchText: String
    ) -> TrackersFilteringResult {
        let selectedWeekday = Weekday.convertToWeekday(selectedDate)
        
        let completedTrackerIDsOnSelectedDate = makeCompletedTrackerIDs(
            from: completedTrackers,
            selectedDate: selectedDate
        )
        
        let completedDaysCountByTrackerID = makeCompletedDaysCountByTrackerID(
            from: completedTrackers
        )
        
        let hasTrackersOnSelectedDate = hasTrackersOnSelectedDate(
            from: categories,
            selectedDate: selectedDate,
            completedTrackerIDsOnSelectedDate: completedTrackerIDsOnSelectedDate,
            completedDaysCountByTrackerID: completedDaysCountByTrackerID
        )
        
        let visibleCategories = makeVisibleCategories(
            from: categories,
            selectedWeekday: selectedWeekday,
            selectedFilter: selectedFilter,
            completedTrackerIDsOnSelectedDate: completedTrackerIDsOnSelectedDate,
            completedDaysCountByTrackerID: completedDaysCountByTrackerID,
            searchText: searchText
        )
        
        let pinnedTrackersToShow = makePinnedTrackersToShow(
            from: visibleCategories
        )
        
        let categorySections = makeCategorySectionsToShow(
            from: visibleCategories
        )
        
        let sectionsToShow: [TrackerSection]
        
        if pinnedTrackersToShow.isEmpty {
            sectionsToShow = categorySections
        } else {
            let pinnedSection = TrackerSection(
                title: R.string.localizable.trackersSectionPinned(),
                trackers: pinnedTrackersToShow,
                kind: .pinned
            )
            
            sectionsToShow = [pinnedSection] + categorySections
        }
        
        return TrackersFilteringResult(
            sectionsToShow: sectionsToShow,
            completedTrackerIDsOnSelectedDate: completedTrackerIDsOnSelectedDate,
            completedDaysCountByTrackerID: completedDaysCountByTrackerID,
            hasTrackersOnSelectedDate: hasTrackersOnSelectedDate
        )
    }
    
    func makeSectionsToShow(
        from categories: [TrackerCategory],
        completedTrackers: [TrackerRecord],
        selectedDate: Date,
        selectedFilter: TrackerFilter,
        searchText: String
    ) -> [TrackerSection] {
        makeFilteringResult(
            from: categories,
            completedTrackers: completedTrackers,
            selectedDate: selectedDate,
            selectedFilter: selectedFilter,
            searchText: searchText
        ).sectionsToShow
    }
    
    func makeCompletedTrackerIDs(
        from completedTrackers: [TrackerRecord],
        selectedDate: Date
    ) -> Set<UUID> {
        Set(
            completedTrackers
                .filter { $0.date == selectedDate }
                .map { $0.trackerID }
        )
    }
    
    func makeCompletedDaysCountByTrackerID(
        from completedTrackers: [TrackerRecord]
    ) -> [UUID: Int] {
        Dictionary(
            grouping: completedTrackers,
            by: { $0.trackerID }
        ).mapValues { $0.count }
    }
    
    func hasTrackersOnSelectedDate(
        from categories: [TrackerCategory],
        selectedDate: Date,
        completedTrackerIDsOnSelectedDate: Set<UUID>,
        completedDaysCountByTrackerID: [UUID: Int]
    ) -> Bool {
        let selectedWeekday = Weekday.convertToWeekday(selectedDate)
        
        return categories.contains { category in
            category.trackers.contains { tracker in
                shouldShowTracker(
                    tracker,
                    selectedWeekday: selectedWeekday,
                    completedTrackerIDsOnSelectedDate: completedTrackerIDsOnSelectedDate,
                    completedDaysCountByTrackerID: completedDaysCountByTrackerID
                )
            }
        }
    }
    
    // MARK: - Helpers
    private func makeVisibleCategories(
        from categories: [TrackerCategory],
        selectedWeekday: Weekday,
        selectedFilter: TrackerFilter,
        completedTrackerIDsOnSelectedDate: Set<UUID>,
        completedDaysCountByTrackerID: [UUID: Int],
        searchText: String
    ) -> [TrackerCategory] {
        categories.compactMap { category in
            let filteredTrackers = category.trackers
                .filter { tracker in
                    shouldShowTracker(
                        tracker,
                        selectedWeekday: selectedWeekday,
                        completedTrackerIDsOnSelectedDate: completedTrackerIDsOnSelectedDate,
                        completedDaysCountByTrackerID: completedDaysCountByTrackerID
                    )
                    && matchesSearchText(
                        tracker,
                        searchText: searchText
                    )
                    && matchesSelectedFilter(
                        tracker,
                        completedTrackerIDsOnSelectedDate: completedTrackerIDsOnSelectedDate,
                        selectedFilter: selectedFilter
                    )
                }
                .sorted {
                    compareTrackersByTitleAndID($0, $1)
                }
            
            guard !filteredTrackers.isEmpty else {
                return nil
            }
            
            return TrackerCategory(
                categoryID: category.categoryID,
                title: category.title,
                trackers: filteredTrackers
            )
        }
    }
    
    private func makePinnedTrackersToShow(
        from visibleCategories: [TrackerCategory]
    ) -> [Tracker] {
        visibleCategories
            .flatMap { $0.trackers }
            .filter { $0.isPinned }
            .sorted {
                compareTrackersByTitleAndID($0, $1)
            }
    }
    
    private func makeCategorySectionsToShow(
        from visibleCategories: [TrackerCategory]
    ) -> [TrackerSection] {
        visibleCategories.compactMap { category in
            let trackers = category.trackers.filter {
                !$0.isPinned
            }
            
            guard !trackers.isEmpty else {
                return nil
            }
            
            return TrackerSection(
                title: category.title,
                trackers: trackers,
                kind: .category(id: category.categoryID)
            )
        }
    }
    
    private func shouldShowTracker(
        _ tracker: Tracker,
        selectedWeekday: Weekday,
        completedTrackerIDsOnSelectedDate: Set<UUID>,
        completedDaysCountByTrackerID: [UUID: Int]
    ) -> Bool {
        let schedule = tracker.schedule
        
        if schedule.isEmpty {
            // Нерегулярное событие
            return completedTrackerIDsOnSelectedDate.contains(tracker.id)
                || completedDaysCountByTrackerID[tracker.id] == nil
        } else {
            // Регулярное событие
            return schedule.contains(selectedWeekday)
        }
    }
    
    private func compareTrackersByTitleAndID(
        _ lhs: Tracker,
        _ rhs: Tracker
    ) -> Bool {
        let titleComparison = lhs.title.localizedCaseInsensitiveCompare(rhs.title)
        
        if titleComparison == .orderedSame {
            return lhs.id.uuidString < rhs.id.uuidString
        }
        
        return titleComparison == .orderedAscending
    }
    
    private func matchesSearchText(
        _ tracker: Tracker,
        searchText: String
    ) -> Bool {
        let trimmedSearchText = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard !trimmedSearchText.isEmpty else {
            return true
        }
        
        return tracker.title.localizedCaseInsensitiveContains(trimmedSearchText)
    }
    
    private func matchesSelectedFilter(
        _ tracker: Tracker,
        completedTrackerIDsOnSelectedDate: Set<UUID>,
        selectedFilter: TrackerFilter
    ) -> Bool {
        let isTrackerCompletedOnSelectedDate = completedTrackerIDsOnSelectedDate.contains(tracker.id)
        
        switch selectedFilter {
        case .all, .today:
            return true
            
        case .completed:
            return isTrackerCompletedOnSelectedDate
            
        case .incomplete:
            return !isTrackerCompletedOnSelectedDate
        }
    }
}
