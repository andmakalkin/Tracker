import Foundation

final class TrackersModel {
    
    // MARK: - Binding
    var onDataDidUpdate: (() -> Void)?
    
    // MARK: - Dependencies
    private let storage: StorageProtocol
    private let dataProvider: TrackersDataProviderProtocol
    private let filteringService: TrackersFilteringServiceProtocol
    
    // MARK: - Data
    private var categories = [TrackerCategory]()
    private var completedTrackers = [TrackerRecord]()
    
    // MARK: - Initialization
    init(
        storage: StorageProtocol,
        dataProvider: TrackersDataProviderProtocol,
        filteringService: TrackersFilteringServiceProtocol
    ) {
        self.storage = storage
        self.dataProvider = dataProvider
        self.filteringService = filteringService
        
        self.dataProvider.delegate = self
    }
    
    // MARK: - Public Methods
    func loadData() {
        loadDataFromProvider()
        onDataDidUpdate?()
    }
    
    func makeFilteringResult(
        selectedDate: Date,
        selectedFilter: TrackerFilter,
        searchText: String
    ) -> TrackersFilteringResult {
        filteringService.makeFilteringResult(
            from: categories,
            completedTrackers: completedTrackers,
            selectedDate: selectedDate,
            selectedFilter: selectedFilter,
            searchText: searchText
        )
    }
    
    func toggleTrackerCompletion(
        _ tracker: Tracker,
        selectedDate: Date
    ) throws {
        let trackerRecord = TrackerRecord(
            trackerID: tracker.id,
            date: selectedDate
        )
        
        let completedTrackerIDsOnSelectedDate = filteringService.makeCompletedTrackerIDs(
            from: completedTrackers,
            selectedDate: selectedDate
        )
        
        if completedTrackerIDsOnSelectedDate.contains(tracker.id) {
            try storage.deleteTrackerRecord(trackerRecord)
        } else {
            try storage.addTrackerRecord(trackerRecord)
        }
    }
    
    func toggleTrackerPin(_ tracker: Tracker) throws {
        try storage.updateTrackerPinState(
            trackerID: tracker.id,
            isPinned: !tracker.isPinned
        )
    }
    
    func deleteTracker(_ tracker: Tracker) throws {
        try storage.deleteTracker(tracker)
    }
    
    // MARK: - Data Updates
    private func loadDataFromProvider() {
        categories = dataProvider.categories
        completedTrackers = dataProvider.completedTrackers
    }
}

// MARK: - TrackersDataProviderDelegateProtocol
extension TrackersModel: TrackersDataProviderDelegateProtocol {
    
    func categoriesDidUpdate() {
        categories = dataProvider.categories
        onDataDidUpdate?()
    }
    
    func completedTrackersDidUpdate() {
        completedTrackers = dataProvider.completedTrackers
        onDataDidUpdate?()
    }
}
