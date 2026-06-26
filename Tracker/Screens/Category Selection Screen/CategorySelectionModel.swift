import Foundation

final class CategorySelectionModel {
     
    // MARK: - Binding
    var onDataDidUpdate: (() -> Void)?
    
    // MARK: - Dependencies
    private let dataProvider: TrackersDataProviderProtocol
    private let storage: StorageProtocol
    
    // MARK: - Initialization
    init(
        dataProvider: TrackersDataProviderProtocol,
        storage: StorageProtocol
    ) {
        self.dataProvider = dataProvider
        self.storage = storage
        
        self.dataProvider.delegate = self
    }
    
    // MARK: - Public Methods
    func fetchCategories() -> [TrackerCategory] {
        dataProvider.categories
    }
    
    func deleteCategory(_ category: TrackerCategory) {
        do {
            try storage.deleteTrackerCategory(category)
        } catch {
            AppLogger.categorySelectionModel.failure(
                "не удалось удалить категорию",
                error: error
            )
        }
    }
}

// MARK: - TrackersDataProviderDelegateProtocol
extension CategorySelectionModel: TrackersDataProviderDelegateProtocol {
    
    func categoriesDidUpdate() {
        onDataDidUpdate?()
    }
    
    func completedTrackersDidUpdate() { }
}
