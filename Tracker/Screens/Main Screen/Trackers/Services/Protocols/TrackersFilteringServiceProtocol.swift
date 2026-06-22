import Foundation

protocol TrackersFilteringServiceProtocol: AnyObject {
    func makeFilteringResult(
        from categories: [TrackerCategory],
        completedTrackers: [TrackerRecord],
        selectedDate: Date,
        selectedFilter: TrackerFilter,
        searchText: String
    ) -> TrackersFilteringResult
    
    func makeSectionsToShow(
        from categories: [TrackerCategory],
        completedTrackers: [TrackerRecord],
        selectedDate: Date,
        selectedFilter: TrackerFilter,
        searchText: String
    ) -> [TrackerSection]
    
    func makeCompletedTrackerIDs(
        from completedTrackers: [TrackerRecord],
        selectedDate: Date
    ) -> Set<UUID>
    
    func makeCompletedDaysCountByTrackerID(
        from completedTrackers: [TrackerRecord]
    ) -> [UUID: Int]
    
    func hasTrackersOnSelectedDate(
        from categories: [TrackerCategory],
        selectedDate: Date,
        completedTrackerIDsOnSelectedDate: Set<UUID>,
        completedDaysCountByTrackerID: [UUID: Int]
    ) -> Bool
}
