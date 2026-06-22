import CoreData
import Foundation

final class TrackerStore {
    
    // MARK: - Dependencies
    private let context: NSManagedObjectContext
    private let entityProvider: CoreDataEntityProvider
    private let mapper: CoreDataMapper
    
    // MARK: - Initialization
    init(
        context: NSManagedObjectContext,
        entityProvider: CoreDataEntityProvider? = nil,
        mapper: CoreDataMapper = CoreDataMapper()
    ) {
        self.context = context
        self.entityProvider = entityProvider ?? CoreDataEntityProvider(context: context)
        self.mapper = mapper
    }
}

// MARK: - TrackerStoreProtocol
extension TrackerStore: TrackerStoreProtocol {
    
    func addTracker(_ tracker: Tracker, to category: TrackerCategory) throws {
        let categoryEntity = try entityProvider.fetchCategory(
            with: category.categoryID
        )
        
        let trackerEntity = TrackerCoreData(context: context)
        trackerEntity.trackerID = tracker.id
        trackerEntity.title = tracker.title
        trackerEntity.color = tracker.color
        trackerEntity.emoji = tracker.emoji
        trackerEntity.schedule = tracker.schedule as NSSet
        trackerEntity.isPinned = tracker.isPinned
        trackerEntity.category = categoryEntity
        
        try context.saveContextIfNeeded()
        
        AppLogger.trackerStore.success("добавлен новый трекер")
    }
    
    func updateTracker(_ tracker: Tracker, in category: TrackerCategory) throws {
        let trackerEntity = try entityProvider.fetchTracker(with: tracker.id)
        let categoryEntity = try entityProvider.fetchCategory(
            with: category.categoryID
        )
        
        trackerEntity.title = tracker.title
        trackerEntity.color = tracker.color
        trackerEntity.emoji = tracker.emoji
        trackerEntity.schedule = tracker.schedule as NSSet
        trackerEntity.isPinned = tracker.isPinned
        trackerEntity.category = categoryEntity
        
        try context.saveContextIfNeeded()
        
        AppLogger.trackerStore.success("обновлён трекер")
    }
    
    func updateTrackerPinState(trackerID: UUID, isPinned: Bool) throws {
        let trackerEntity = try entityProvider.fetchTracker(with: trackerID)
        trackerEntity.isPinned = isPinned
        
        try context.saveContextIfNeeded()
        
        AppLogger.trackerStore.success("обновлено состояние закрепления трекера")
    }
    
    func deleteTracker(_ tracker: Tracker) throws {
        let trackerEntity = try entityProvider.fetchTracker(with: tracker.id)
        
        context.delete(trackerEntity)
        try context.saveContextIfNeeded()
        
        AppLogger.trackerStore.success("удалён трекер")
    }
    
    func fetchTrackerCategory(for tracker: Tracker) throws -> TrackerCategory {
        let trackerEntity = try entityProvider.fetchTracker(with: tracker.id)
        
        guard let categoryEntity = trackerEntity.category else {
            throw CoreDataMapper.CoreDataMapperError.categoryMappingFailed
        }
        
        return try mapper.makeTrackerCategory(from: categoryEntity)
    }
}
