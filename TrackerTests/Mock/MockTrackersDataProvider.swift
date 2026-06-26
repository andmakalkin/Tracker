import Foundation
@testable import Tracker

final class MockTrackersDataProvider: TrackersDataProviderProtocol {
    
    // MARK: - Delegate
    weak var delegate: TrackersDataProviderDelegateProtocol?
    
    // MARK: - Data
    let categories: [TrackerCategory]
    let completedTrackers: [TrackerRecord]
    
    // MARK: - Initialization
    init(
        categories: [TrackerCategory] = [],
        completedTrackers: [TrackerRecord] = []
    ) {
        self.categories = categories
        self.completedTrackers = completedTrackers
    }
}
