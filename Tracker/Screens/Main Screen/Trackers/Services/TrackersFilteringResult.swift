import Foundation

struct TrackersFilteringResult {
    let sectionsToShow: [TrackerSection]
    let completedTrackerIDsOnSelectedDate: Set<UUID>
    let completedDaysCountByTrackerID: [UUID: Int]
    let hasTrackersOnSelectedDate: Bool
}
