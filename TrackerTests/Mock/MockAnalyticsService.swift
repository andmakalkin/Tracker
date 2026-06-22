import Foundation
@testable import Tracker

final class MockAnalyticsService: AnalyticsServiceProtocol {
    func report(
        event: AnalyticsServiceEvent,
        screen: AnalyticsServiceScreen,
        item: AnalyticsServiceItem?
    ) { }
}
