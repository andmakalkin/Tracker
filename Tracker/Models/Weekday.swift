import Foundation
import RswiftResources

enum Weekday: String, CaseIterable, Codable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday
    
    static func convertToWeekday(_ date: Date) -> Weekday {
        let weekdayNumber = Calendar.current.component(.weekday, from: date)
        
        switch weekdayNumber {
        case 1:
            return .sunday
        case 2:
            return .monday
        case 3:
            return .tuesday
        case 4:
            return .wednesday
        case 5:
            return .thursday
        case 6:
            return .friday
        case 7:
            return .saturday
        default:
            return .monday
        }
    }
    
    var shortName: String {
        switch self {
        case .monday:
            return R.string.localizable.globalDayMondayShort()
        case .tuesday:
            return R.string.localizable.globalDayTuesdayShort()
        case .wednesday:
            return R.string.localizable.globalDayWednesdayShort()
        case .thursday:
            return R.string.localizable.globalDayThursdayShort()
        case .friday:
            return R.string.localizable.globalDayFridayShort()
        case .saturday:
            return R.string.localizable.globalDaySaturdayShort()
        case .sunday:
            return R.string.localizable.globalDaySundayShort()
        }
    }
    
    var fullName: String {
        switch self {
        case .monday:
            return R.string.localizable.globalDayMonday()
        case .tuesday:
            return R.string.localizable.globalDayTuesday()
        case .wednesday:
            return R.string.localizable.globalDayWednesday()
        case .thursday:
            return R.string.localizable.globalDayThursday()
        case .friday:
            return R.string.localizable.globalDayFriday()
        case .saturday:
            return R.string.localizable.globalDaySaturday()
        case .sunday:
            return R.string.localizable.globalDaySunday()
        }
    }
}
