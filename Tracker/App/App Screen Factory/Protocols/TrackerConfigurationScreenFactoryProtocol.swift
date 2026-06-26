import UIKit

protocol TrackerConfigurationScreenFactoryProtocol: AnyObject {
    func makeScheduleSelectionScreen(
        schedule: Set<Weekday>,
        delegate: ScheduleSelectionViewControllerDelegateProtocol
    ) -> UIViewController
    
    func makeCategorySelectionScreen(
        selectedCategory: TrackerCategory?,
        delegate: CategorySelectionViewControllerDelegateProtocol
    ) -> UIViewController
}
