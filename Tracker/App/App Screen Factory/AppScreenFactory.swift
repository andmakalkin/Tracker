import UIKit

final class AppScreenFactory {
    
    // MARK: - Dependencies
    private let storage: StorageProtocol
    private let analyticsService: AnalyticsServiceProtocol
    private let alertPresenter: AlertPresenterProtocol
    private let filteringService: TrackersFilteringServiceProtocol
    
    // MARK: - Initialization
    init(
        storage: StorageProtocol = Storage(),
        analyticsService: AnalyticsServiceProtocol = AnalyticsService(),
        alertPresenter: AlertPresenterProtocol = AlertPresenter(),
        filteringService: TrackersFilteringServiceProtocol = TrackersFilteringService()
    ) {
        self.storage = storage
        self.analyticsService = analyticsService
        self.alertPresenter = alertPresenter
        self.filteringService = filteringService
    }
    
    // MARK: - Onboarding
    func makeOnboardingViewController() -> OnboardingViewController {
        OnboardingViewController(
            screenFactory: self,
            analyticsService: analyticsService
        )
    }
    
    // MARK: - Main Screen
    func makeTabBarController() -> TabBarController {
        TabBarController(
            trackersViewController: makeTrackersViewController(),
            statisticsViewController: makeStatisticsViewController()
        )
    }
    
    // MARK: - Trackers Screen
    private func makeTrackersViewController(
        selectedDate: Date = Calendar.current.startOfDay(for: Date()),
        selectedFilter: TrackerFilter = .all
    ) -> TrackersViewController {
        TrackersViewController(
            viewModel: makeTrackersViewModel(
                selectedDate: selectedDate,
                selectedFilter: selectedFilter
            ),
            screenFactory: self,
            alertPresenter: alertPresenter,
            analyticsService: analyticsService
        )
    }
    
    private func makeTrackersViewModel(
        selectedDate: Date,
        selectedFilter: TrackerFilter
    ) -> TrackersViewModel {
        let model = TrackersModel(
            storage: storage,
            dataProvider: makeTrackersDataProvider(),
            filteringService: filteringService
        )
        
        return TrackersViewModel(
            model: model,
            selectedDate: selectedDate,
            selectedFilter: selectedFilter
        )
    }
    
    // MARK: - Statistics Screen
    private func makeStatisticsViewController() -> StatisticsViewController {
        StatisticsViewController(
            viewModel: makeStatisticsViewModel(),
            analyticsService: analyticsService
        )
    }
    
    private func makeStatisticsViewModel() -> StatisticsViewModel {
        let model = StatisticsModel(
            dataProvider: makeTrackersDataProvider()
        )
        
        return StatisticsViewModel(
            model: model
        )
    }
    
    // MARK: - Helpers
    // Создаём отдельный DataProvider для каждого экрана,
    // потому что DataProvider хранит delegate.
    // Общий экземпляр мог бы перезаписать delegate между экранами.
    private func makeTrackersDataProvider() -> TrackersDataProviderProtocol {
        TrackersDataProvider()
    }
    
    private func makeNavigationController(
        rootViewController: UIViewController
    ) -> UINavigationController {
        let navigationController = UINavigationController(
            rootViewController: rootViewController
        )
        
        navigationController.isNavigationBarHidden = true
        navigationController.modalPresentationStyle = .pageSheet
        navigationController.modalTransitionStyle = .coverVertical
        
        return navigationController
    }
}

// MARK: - OnboardingScreenFactoryProtocol
extension AppScreenFactory: OnboardingScreenFactoryProtocol {
    
    func makeMainScreen() -> UIViewController {
        makeTabBarController()
    }
}

// MARK: - TrackersScreenFactoryProtocol
extension AppScreenFactory: TrackersScreenFactoryProtocol {
    
    func makeTrackerTypeSelectionScreen() -> UIViewController {
        let trackerTypeSelectionViewController = TrackerTypeSelectionViewController(
            screenFactory: self,
            analyticsService: analyticsService
        )
        
        return makeNavigationController(
            rootViewController: trackerTypeSelectionViewController
        )
    }
    
    func makeTrackerConfigurationScreen(
        for tracker: Tracker
    ) -> UIViewController {
        let trackerConfigurationViewController = TrackerConfigurationViewController(
            tracker: tracker,
            screenFactory: self,
            storage: storage,
            analyticsService: analyticsService
        )
        
        return makeNavigationController(
            rootViewController: trackerConfigurationViewController
        )
    }
    
    func makeTrackerFiltersScreen(
        selectedFilter: TrackerFilter,
        delegate: TrackerFiltersViewControllerDelegateProtocol
    ) -> UIViewController {
        let trackerFiltersViewController = TrackerFiltersViewController(
            selectedFilter: selectedFilter,
            analyticsService: analyticsService
        )
        
        trackerFiltersViewController.delegate = delegate
        
        return trackerFiltersViewController
    }
}

// MARK: - TrackerTypeSelectionScreenFactoryProtocol
extension AppScreenFactory: TrackerTypeSelectionScreenFactoryProtocol {
    
    func makeTrackerConfigurationScreen(
        trackerType: TrackerType
    ) -> UIViewController {
        TrackerConfigurationViewController(
            trackerType: trackerType,
            screenFactory: self,
            storage: storage,
            analyticsService: analyticsService
        )
    }
}

// MARK: - TrackerConfigurationScreenFactoryProtocol
extension AppScreenFactory: TrackerConfigurationScreenFactoryProtocol {
    
    func makeScheduleSelectionScreen(
        schedule: Set<Weekday>,
        delegate: ScheduleSelectionViewControllerDelegateProtocol
    ) -> UIViewController {
        let scheduleSelectionViewController = ScheduleSelectionViewController(
            schedule: schedule,
            analyticsService: analyticsService
        )
        
        scheduleSelectionViewController.delegate = delegate
        
        return scheduleSelectionViewController
    }
    
    func makeCategorySelectionScreen(
        selectedCategory: TrackerCategory?,
        delegate: CategorySelectionViewControllerDelegateProtocol
    ) -> UIViewController {
        let model = CategorySelectionModel(
            dataProvider: makeTrackersDataProvider(),
            storage: storage
        )
        
        let viewModel = CategorySelectionViewModel(
            selectedCategory: selectedCategory,
            model: model
        )
        
        let categorySelectionViewController = CategorySelectionViewController(
            viewModel: viewModel,
            screenFactory: self,
            alertPresenter: alertPresenter,
            analyticsService: analyticsService
        )
        
        categorySelectionViewController.delegate = delegate
        
        return categorySelectionViewController
    }
}

// MARK: - CategorySelectionScreenFactoryProtocol
extension AppScreenFactory: CategorySelectionScreenFactoryProtocol {
    
    func makeNewCategoryConfigurationScreen() -> UIViewController {
        CategoryConfigurationViewController(
            storage: storage,
            analyticsService: analyticsService
        )
    }
    
    func makeCategoryEditingScreen(
        for category: TrackerCategory
    ) -> UIViewController {
        CategoryConfigurationViewController(
            editingCategory: category,
            storage: storage,
            analyticsService: analyticsService
        )
    }
}
