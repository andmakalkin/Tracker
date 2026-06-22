import Foundation

protocol AnalyticsServiceProtocol: AnyObject {
    func report(
        event: AnalyticsServiceEvent,
        screen: AnalyticsServiceScreen,
        item: AnalyticsServiceItem?
    )
}

extension AnalyticsServiceProtocol {
    func report(
        event: AnalyticsServiceEvent,
        screen: AnalyticsServiceScreen
    ) {
        report(
            event: event,
            screen: screen,
            item: nil
        )
    }
}
