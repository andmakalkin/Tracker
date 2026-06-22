import UIKit

protocol TrackerTypeSelectionScreenFactoryProtocol: AnyObject {
    func makeTrackerConfigurationScreen(trackerType: TrackerType) -> UIViewController
}
