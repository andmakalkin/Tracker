import Foundation
import RswiftResources

enum TrackerFilter: CaseIterable {
    case all
    case today
    case completed
    case incomplete
    
    var title: String {
        switch self {
        case .all:
            R.string.localizable.trackerFiltersCellAllTrackers()
        case .today:
            R.string.localizable.trackerFiltersCellTrackersForToday()
        case .completed:
            R.string.localizable.trackerFiltersCellCompleted()
        case .incomplete:
            R.string.localizable.trackerFiltersCellIncomplete()
        }
    }
}
