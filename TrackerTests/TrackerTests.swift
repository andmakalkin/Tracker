import XCTest
import SnapshotTesting
import UIKit
@testable import Tracker

@MainActor
final class TrackerTests: XCTestCase {
    
    private typealias Factory = TrackerSnapshotFactory
    
    // MARK: - Onboarding
    func testOnboardingViewControllerLight() {
        let viewController = Factory.makeOnboardingViewController()
        
        assertLightSnapshot(of: viewController)
    }
    
    func testOnboardingViewControllerDark() {
        let viewController = Factory.makeOnboardingViewController()
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Tab Bar
    func testTabBarControllerTrackersSelectedLight() {
        let viewController = Factory.makeTabBarController(selectedIndex: 0)
        
        assertLightSnapshot(of: viewController)
    }

    func testTabBarControllerTrackersSelectedDark() {
        let viewController = Factory.makeTabBarController(selectedIndex: 0)
        
        assertDarkSnapshot(of: viewController)
    }

    func testTabBarControllerStatisticsSelectedLight() {
        let viewController = Factory.makeTabBarController(selectedIndex: 1)
        
        assertLightSnapshot(of: viewController)
    }

    func testTabBarControllerStatisticsSelectedDark() {
        let viewController = Factory.makeTabBarController(selectedIndex: 1)
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Trackers
    func testTrackersViewControllerEmptyLight() {
        let viewController = Factory.makeTrackersViewController(
            categories: [],
            completedTrackers: []
        )
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackersViewControllerEmptyDark() {
        let viewController = Factory.makeTrackersViewController(
            categories: [],
            completedTrackers: []
        )
        
        assertDarkSnapshot(of: viewController)
    }

    func testTrackersViewControllerContentLight() {
        let viewController = Factory.makeTrackersViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackersViewControllerContentDark() {
        let viewController = Factory.makeTrackersViewController()
        
        assertDarkSnapshot(of: viewController)
    }

    func testTrackersViewControllerNotFoundStubLight() {
        let viewController = Factory.makeTrackersViewController(
            completedTrackers: [],
            selectedFilter: .completed
        )
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackersViewControllerNotFoundStubDark() {
        let viewController = Factory.makeTrackersViewController(
            completedTrackers: [],
            selectedFilter: .completed
        )
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Statistics
    func testStatisticsViewControllerEmptyLight() {
        let viewController = Factory.makeStatisticsViewController(
            categories: [],
            completedTrackers: []
        )
        
        assertLightSnapshot(of: viewController)
    }
    
    func testStatisticsViewControllerEmptyDark() {
        let viewController = Factory.makeStatisticsViewController(
            categories: [],
            completedTrackers: []
        )
        
        assertDarkSnapshot(of: viewController)
    }
    
    func testStatisticsViewControllerContentLight() {
        let viewController = Factory.makeStatisticsViewController()
        
        assertLightSnapshot(of: viewController)
    }
    
    func testStatisticsViewControllerContentDark() {
        let viewController = Factory.makeStatisticsViewController()
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Tracker Filters
    func testTrackerFiltersViewControllerAllLight() {
        let viewController = Factory.makeTrackerFiltersViewController(selectedFilter: .all)
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackerFiltersViewControllerAllDark() {
        let viewController = Factory.makeTrackerFiltersViewController(selectedFilter: .all)
        
        assertDarkSnapshot(of: viewController)
    }

    func testTrackerFiltersViewControllerCompletedLight() {
        let viewController = Factory.makeTrackerFiltersViewController(selectedFilter: .completed)
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackerFiltersViewControllerCompletedDark() {
        let viewController = Factory.makeTrackerFiltersViewController(selectedFilter: .completed)
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Tracker Type Selection
    func testTrackerTypeSelectionViewControllerLight() {
        let viewController = Factory.makeTrackerTypeSelectionViewController()
        
        assertLightSnapshot(of: viewController)
    }
    
    func testTrackerTypeSelectionViewControllerDark() {
        let viewController = Factory.makeTrackerTypeSelectionViewController()
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Tracker Configuration
    func testTrackerConfigurationViewControllerNewRegularLight() {
        let viewController = Factory.makeNewRegularTrackerConfigurationViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerNewRegularDark() {
        let viewController = Factory.makeNewRegularTrackerConfigurationViewController()
        
        assertDarkSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerNewIrregularLight() {
        let viewController = Factory.makeNewIrregularTrackerConfigurationViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerNewIrregularDark() {
        let viewController = Factory.makeNewIrregularTrackerConfigurationViewController()
        
        assertDarkSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerEditRegularLight() {
        let viewController = Factory.makeEditRegularTrackerConfigurationViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerEditRegularDark() {
        let viewController = Factory.makeEditRegularTrackerConfigurationViewController()
        
        assertDarkSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerEditIrregularLight() {
        let viewController = Factory.makeEditIrregularTrackerConfigurationViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testTrackerConfigurationViewControllerEditIrregularDark() {
        let viewController = Factory.makeEditIrregularTrackerConfigurationViewController()
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Schedule Selection
    func testScheduleSelectionViewControllerLight() {
        let viewController = Factory.makeScheduleSelectionViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testScheduleSelectionViewControllerDark() {
        let viewController = Factory.makeScheduleSelectionViewController()
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Category Selection
    func testCategorySelectionViewControllerEmptyLight() {
        let viewController = Factory.makeCategorySelectionViewController(
            categories: []
        )
        
        assertLightSnapshot(of: viewController)
    }

    func testCategorySelectionViewControllerEmptyDark() {
        let viewController = Factory.makeCategorySelectionViewController(
            categories: []
        )
        
        assertDarkSnapshot(of: viewController)
    }

    func testCategorySelectionViewControllerContentLight() {
        let viewController = Factory.makeCategorySelectionViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testCategorySelectionViewControllerContentDark() {
        let viewController = Factory.makeCategorySelectionViewController()
        
        assertDarkSnapshot(of: viewController)
    }

    func testCategorySelectionViewControllerSelectedCategoryLight() {
        let viewController = Factory.makeCategorySelectionViewController(
            selectedCategory: TrackerSnapshotFixture.healthCategory
        )
        
        assertLightSnapshot(of: viewController)
    }

    func testCategorySelectionViewControllerSelectedCategoryDark() {
        let viewController = Factory.makeCategorySelectionViewController(
            selectedCategory: TrackerSnapshotFixture.healthCategory
        )
        
        assertDarkSnapshot(of: viewController)
    }
    
    // MARK: - Category Configuration
    func testCategoryConfigurationViewControllerNewLight() {
        let viewController = Factory.makeCategoryConfigurationViewController()
        
        assertLightSnapshot(of: viewController)
    }

    func testCategoryConfigurationViewControllerNewDark() {
        let viewController = Factory.makeCategoryConfigurationViewController()
        
        assertDarkSnapshot(of: viewController)
    }

    func testCategoryConfigurationViewControllerEditLight() {
        let viewController = Factory.makeCategoryConfigurationViewController(
            editingCategory: TrackerSnapshotFixture.healthCategory
        )
        
        assertLightSnapshot(of: viewController)
    }

    func testCategoryConfigurationViewControllerEditDark() {
        let viewController = Factory.makeCategoryConfigurationViewController(
            editingCategory: TrackerSnapshotFixture.healthCategory
        )
        
        assertDarkSnapshot(of: viewController)
    }
}

// MARK: - Snapshot
private extension TrackerTests {
    
    func assertLightSnapshot(
        of viewController: UIViewController,
        file: StaticString = #file,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertSnapshot(
            of: viewController,
            as: .image(
                on: .iPhoneX,
                traits: .init(userInterfaceStyle: .light)
            ),
            file: file,
            testName: testName,
            line: line,
        )
    }
    
    func assertDarkSnapshot(
        of viewController: UIViewController,
        file: StaticString = #file,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertSnapshot(
            of: viewController,
            as: .image(
                on: .iPhoneX,
                traits: .init(userInterfaceStyle: .dark)
            ),
            file: file,
            testName: testName,
            line: line
        )
    }
}
