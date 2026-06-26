import Foundation
@testable import Tracker

enum MockStorageError: Error {
    case categoryNotFound
    case trackerNotFound
}

final class MockStorage: StorageProtocol {
    
    // MARK: - Data
    private let categories: [TrackerCategory]
    private let completedTrackers: [TrackerRecord]
    
    // MARK: - Initialization
    init(
        categories: [TrackerCategory] = [],
        completedTrackers: [TrackerRecord] = []
    ) {
        self.categories = categories
        self.completedTrackers = completedTrackers
    }
    
    // MARK: - StorageProtocol
    func fetchTrackerCategory(with id: UUID) throws -> TrackerCategory {
        guard let category = categories.first(where: { $0.categoryID == id }) else {
            throw MockStorageError.categoryNotFound
        }
        
        return category
    }
    
    func fetchTrackerCategory(for tracker: Tracker) throws -> TrackerCategory {
        guard let category = categories.first(where: { category in
            category.trackers.contains { $0.id == tracker.id }
        }) else {
            throw MockStorageError.trackerNotFound
        }
        
        return category
    }
    
    func categoryExists(with title: String, excluding category: TrackerCategory?) throws -> Bool {
        false
    }
    
    func fetchTrackerRecordsCount(for trackerID: UUID) throws -> Int {
        completedTrackers.filter { $0.trackerID == trackerID }.count
    }
    
    func addTracker(_ tracker: Tracker, to category: TrackerCategory) throws { }
    func updateTracker(_ tracker: Tracker, in category: TrackerCategory) throws { }
    func updateTrackerPinState(trackerID: UUID, isPinned: Bool) throws { }
    func deleteTracker(_ tracker: Tracker) throws { }
    func addTrackerCategory(_ trackerCategory: TrackerCategory) throws { }
    func deleteTrackerCategory(_ trackerCategory: TrackerCategory) throws { }
    func updateTrackerCategory(_ trackerCategory: TrackerCategory, newTitle: String) throws { }
    func addTrackerRecord(_ trackerRecord: TrackerRecord) throws { }
    func deleteTrackerRecord(_ trackerRecord: TrackerRecord) throws { }
}
