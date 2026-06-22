import Foundation
 
protocol CategorySelectionViewControllerDelegateProtocol: AnyObject {
    func didSelectCategory(_ category: TrackerCategory)
}
