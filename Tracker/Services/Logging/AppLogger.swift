import OSLog

enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "Tracker"
    
    static let nsManagedObjectContext = Logger(
        subsystem: subsystem,
        category: "NSManagedObjectContext"
    )

    static let coreDataStack = Logger(
        subsystem: subsystem,
        category: "CoreDataStack"
    )

    static let trackerCategoryStore = Logger(
        subsystem: subsystem,
        category: "TrackerCategoryStore"
    )
    
    static let trackerRecordStore = Logger(
        subsystem: subsystem,
        category: "TrackerRecordStore"
    )
    
    static let trackerStore = Logger(
        subsystem: subsystem,
        category: "TrackerStore"
    )
    
    static let trackersDataProvider = Logger(
        subsystem: subsystem,
        category: "TrackersDataProvider"
    )
    
    static let categoryConfigurationViewController = Logger(
        subsystem: subsystem,
        category: "CategoryConfigurationViewController"
    )
    
    static let categorySelectionModel = Logger(
        subsystem: subsystem,
        category: "CategorySelectionModel"
    )
    
    static let collectionViewController = Logger(
        subsystem: subsystem,
        category: "CollectionViewController"
    )
    
    static let trackersViewController = Logger(
        subsystem: subsystem,
        category: "TrackersViewController"
    )
    
    static let trackersViewModel = Logger(
        subsystem: subsystem,
        category: "TrackersViewModel"
    )
    
    static let tableViewController = Logger(
        subsystem: subsystem,
        category: "TableViewController"
    )
    
    static let trackerConfigurationViewController = Logger(
        subsystem: subsystem,
        category: "TrackerConfigurationViewController"
    )
    
    static let trackerConfigurationViewModel = Logger(
        subsystem: subsystem,
        category: "TrackerConfigurationViewModel"
    )
    
    static let trackerConfigurationModel = Logger(
        subsystem: subsystem,
        category: "TrackerConfigurationModel"
    )
    
    static let trackerFiltersViewController = Logger(
        subsystem: subsystem,
        category: "TrackerFiltersViewController"
    )
    
    static let analyticsService = Logger(
        subsystem: subsystem,
        category: "AnalyticsService"
    )
}
