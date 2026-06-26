import Foundation

protocol TrackersDataProviderProtocol: AnyObject {
    var delegate: TrackersDataProviderDelegateProtocol? { get set }
    var categories: [TrackerCategory] { get }
    var completedTrackers: [TrackerRecord] { get }
}
