import UIKit

protocol TrackersScreenFactoryProtocol: AnyObject {
    func makeTrackerTypeSelectionScreen() -> UIViewController
    func makeTrackerConfigurationScreen(for tracker: Tracker) -> UIViewController
    func makeTrackerFiltersScreen(
        selectedFilter: TrackerFilter,
        delegate: TrackerFiltersViewControllerDelegateProtocol
    ) -> UIViewController
}
