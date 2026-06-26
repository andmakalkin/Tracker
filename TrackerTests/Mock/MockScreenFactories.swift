import UIKit
@testable import Tracker

final class MockOnboardingScreenFactory: OnboardingScreenFactoryProtocol {
    func makeMainScreen() -> UIViewController {
        UIViewController()
    }
}

final class MockTrackersScreenFactory: TrackersScreenFactoryProtocol {
    func makeTrackerTypeSelectionScreen() -> UIViewController {
        UIViewController()
    }
    
    func makeTrackerConfigurationScreen(
        for tracker: Tracker
    ) -> UIViewController {
        UIViewController()
    }
    
    func makeTrackerFiltersScreen(
        selectedFilter: TrackerFilter,
        delegate: TrackerFiltersViewControllerDelegateProtocol
    ) -> UIViewController {
        UIViewController()
    }
}

final class MockTrackerTypeSelectionScreenFactory: TrackerTypeSelectionScreenFactoryProtocol {
    func makeTrackerConfigurationScreen(
        trackerType: TrackerType
    ) -> UIViewController {
        UIViewController()
    }
}

final class MockTrackerConfigurationScreenFactory: TrackerConfigurationScreenFactoryProtocol {
    func makeScheduleSelectionScreen(
        schedule: Set<Weekday>,
        delegate: ScheduleSelectionViewControllerDelegateProtocol
    ) -> UIViewController {
        UIViewController()
    }
    
    func makeCategorySelectionScreen(
        selectedCategory: TrackerCategory?,
        delegate: CategorySelectionViewControllerDelegateProtocol
    ) -> UIViewController {
        UIViewController()
    }
}

final class MockCategorySelectionScreenFactory: CategorySelectionScreenFactoryProtocol {
    func makeNewCategoryConfigurationScreen() -> UIViewController {
        UIViewController()
    }
    
    func makeCategoryEditingScreen(
        for category: TrackerCategory
    ) -> UIViewController {
        UIViewController()
    }
}
