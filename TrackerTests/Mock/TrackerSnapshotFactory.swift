import UIKit
@testable import Tracker

@MainActor
enum TrackerSnapshotFactory {
    
    // MARK: - Dependencies
    static func makeAnalyticsService() -> MockAnalyticsService {
        MockAnalyticsService()
    }
    
    static func makeAlertPresenter() -> MockAlertPresenter {
        MockAlertPresenter()
    }
    
    static func makeStorage(
        categories: [TrackerCategory] = TrackerSnapshotFixture.categories,
        completedTrackers: [TrackerRecord] = TrackerSnapshotFixture.completedTrackers
    ) -> MockStorage {
        MockStorage(
            categories: categories,
            completedTrackers: completedTrackers
        )
    }
    
    static func makeDataProvider(
        categories: [TrackerCategory] = TrackerSnapshotFixture.categories,
        completedTrackers: [TrackerRecord] = TrackerSnapshotFixture.completedTrackers
    ) -> MockTrackersDataProvider {
        MockTrackersDataProvider(
            categories: categories,
            completedTrackers: completedTrackers
        )
    }
    
    static func makeFilteringService() -> TrackersFilteringService {
        TrackersFilteringService()
    }
    
    static func makeOnboardingScreenFactory() -> MockOnboardingScreenFactory {
        MockOnboardingScreenFactory()
    }
    
    static func makeTrackersScreenFactory() -> MockTrackersScreenFactory {
        MockTrackersScreenFactory()
    }
    
    static func makeTrackerTypeSelectionScreenFactory() -> MockTrackerTypeSelectionScreenFactory {
        MockTrackerTypeSelectionScreenFactory()
    }
    
    static func makeTrackerConfigurationScreenFactory() -> MockTrackerConfigurationScreenFactory {
        MockTrackerConfigurationScreenFactory()
    }
    
    static func makeCategorySelectionScreenFactory() -> MockCategorySelectionScreenFactory {
        MockCategorySelectionScreenFactory()
    }
    
    // MARK: - Factory Methods
    static func makeOnboardingViewController() -> OnboardingViewController {
        OnboardingViewController(
            screenFactory: makeOnboardingScreenFactory(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeTabBarController(selectedIndex: Int) -> TabBarController {
        let viewController = TabBarController(
            trackersViewController: makeTrackersViewController(),
            statisticsViewController: makeStatisticsViewController()
        )
        
        viewController.selectedIndex = selectedIndex
        
        return viewController
    }
    
    static func makeTrackersViewController(
        categories: [TrackerCategory] = TrackerSnapshotFixture.categories,
        completedTrackers: [TrackerRecord] = TrackerSnapshotFixture.completedTrackers,
        selectedDate: Date = TrackerSnapshotFixture.selectedDate,
        selectedFilter: TrackerFilter = .all
    ) -> TrackersViewController {
        let dataProvider = makeDataProvider(
            categories: categories,
            completedTrackers: completedTrackers
        )
        
        let storage = makeStorage(
            categories: categories,
            completedTrackers: completedTrackers
        )
        
        let model = TrackersModel(
            storage: storage,
            dataProvider: dataProvider,
            filteringService: makeFilteringService()
        )
        
        let viewModel = TrackersViewModel(
            model: model,
            selectedDate: selectedDate,
            selectedFilter: selectedFilter
        )
        
        return TrackersViewController(
            viewModel: viewModel,
            screenFactory: makeTrackersScreenFactory(),
            alertPresenter: makeAlertPresenter(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeStatisticsViewController(
        categories: [TrackerCategory] = TrackerSnapshotFixture.categories,
        completedTrackers: [TrackerRecord] = TrackerSnapshotFixture.completedTrackers
    ) -> StatisticsViewController {
        let dataProvider = makeDataProvider(
            categories: categories,
            completedTrackers: completedTrackers
        )
        
        let model = StatisticsModel(
            dataProvider: dataProvider
        )
        
        let viewModel = StatisticsViewModel(
            model: model
        )
        
        return StatisticsViewController(
            viewModel: viewModel,
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeTrackerFiltersViewController(
        selectedFilter: TrackerFilter
    ) -> TrackerFiltersViewController {
        TrackerFiltersViewController(
            selectedFilter: selectedFilter,
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeTrackerTypeSelectionViewController() -> TrackerTypeSelectionViewController {
        TrackerTypeSelectionViewController(
            screenFactory: makeTrackerTypeSelectionScreenFactory(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeNewRegularTrackerConfigurationViewController() -> TrackerConfigurationViewController {
        TrackerConfigurationViewController(
            trackerType: .regular,
            screenFactory: makeTrackerConfigurationScreenFactory(),
            storage: makeStorage(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeNewIrregularTrackerConfigurationViewController() -> TrackerConfigurationViewController {
        TrackerConfigurationViewController(
            trackerType: .irregular,
            screenFactory: makeTrackerConfigurationScreenFactory(),
            storage: makeStorage(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeEditRegularTrackerConfigurationViewController() -> TrackerConfigurationViewController {
        makeEditTrackerConfigurationViewController(
            tracker: TrackerSnapshotFixture.runningTracker
        )
    }
    
    static func makeEditIrregularTrackerConfigurationViewController() -> TrackerConfigurationViewController {
        makeEditTrackerConfigurationViewController(
            tracker: TrackerSnapshotFixture.filmTracker
        )
    }
    
    static func makeEditTrackerConfigurationViewController(
        tracker: Tracker
    ) -> TrackerConfigurationViewController {
        TrackerConfigurationViewController(
            tracker: tracker,
            screenFactory: makeTrackerConfigurationScreenFactory(),
            storage: makeStorage(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeScheduleSelectionViewController() -> ScheduleSelectionViewController {
        ScheduleSelectionViewController(
            schedule: [.monday, .wednesday, .friday],
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeCategorySelectionViewController(
        categories: [TrackerCategory] = TrackerSnapshotFixture.categories,
        selectedCategory: TrackerCategory? = nil
    ) -> CategorySelectionViewController {
        let dataProvider = makeDataProvider(
            categories: categories,
            completedTrackers: []
        )
        
        let storage = makeStorage(
            categories: categories,
            completedTrackers: []
        )
        
        let model = CategorySelectionModel(
            dataProvider: dataProvider,
            storage: storage
        )
        
        let viewModel = CategorySelectionViewModel(
            selectedCategory: selectedCategory,
            model: model
        )
        
        return CategorySelectionViewController(
            viewModel: viewModel,
            screenFactory: makeCategorySelectionScreenFactory(),
            alertPresenter: makeAlertPresenter(),
            analyticsService: makeAnalyticsService()
        )
    }
    
    static func makeCategoryConfigurationViewController(
        editingCategory: TrackerCategory? = nil
    ) -> CategoryConfigurationViewController {
        if let editingCategory {
            return CategoryConfigurationViewController(
                editingCategory: editingCategory,
                storage: makeStorage(),
                analyticsService: makeAnalyticsService()
            )
        }
        
        return CategoryConfigurationViewController(
            storage: makeStorage(),
            analyticsService: makeAnalyticsService()
        )
    }
}
