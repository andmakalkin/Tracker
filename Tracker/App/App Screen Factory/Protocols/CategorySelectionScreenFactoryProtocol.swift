import UIKit

protocol CategorySelectionScreenFactoryProtocol: AnyObject {
    func makeNewCategoryConfigurationScreen() -> UIViewController
    func makeCategoryEditingScreen(for category: TrackerCategory) -> UIViewController
}
