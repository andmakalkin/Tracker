import Foundation

enum AnalyticsServiceItem: String {
    case addTrack = "add_track"
    case track = "track"
    case untrack = "untrack"
    case filter = "filter"
    case pin = "pin"
    case unpin = "unpin"
    case edit = "edit"
    case delete = "delete"
    case date = "date"
    
    case regular = "regular"
    case irregular = "irregular"
    
    case category = "category"
    case schedule = "schedule"
    case emoji = "emoji"
    case color = "color"
    case save = "save"
    case cancel = "cancel"
    
    case addCategory = "add_category"
    
    case select = "select"
    case done = "done"
    case switcher = "switcher"
    case nextPage = "next_page"
}
