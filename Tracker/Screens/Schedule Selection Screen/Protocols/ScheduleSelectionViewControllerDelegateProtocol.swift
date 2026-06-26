import Foundation
 
protocol ScheduleSelectionViewControllerDelegateProtocol: AnyObject {
    func didSelectSchedule(_ schedule: Set<Weekday>)
}
