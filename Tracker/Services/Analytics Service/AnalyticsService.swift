import AppMetricaCore
import Foundation

final class AnalyticsService {
    static func activate() {
        if let configuration = AppMetricaConfiguration(
            apiKey: "669c0b26-8b65-4929-8563-a8dd520fd164"
        ) {
            AppMetrica.activate(with: configuration)
        }
    }
}

// MARK: - AnalyticsServiceProtocol
extension AnalyticsService: AnalyticsServiceProtocol {
    
    func report(
        event: AnalyticsServiceEvent,
        screen: AnalyticsServiceScreen,
        item: AnalyticsServiceItem? = nil
    ) {
        if (event == .open || event == .close) && item != nil {
            AppLogger.analyticsService.logWarning(
                "попытка отправить item для событий open/close"
            )

            return
        }
        
        if event == .click && item == nil {
            AppLogger.analyticsService.logWarning(
                "не указан item для события click"
            )

            return
        }
        
        var params = [AnyHashable: Any]()
        params["screen"] = screen.rawValue
        
        if let item {
            params["item"] = item.rawValue
        }
        
        AppMetrica.reportEvent(
            name: event.rawValue,
            parameters: params,
            onFailure: { error in
                AppLogger.analyticsService.failure(
                    "AppMetrica",
                    error: error
                )
            }
        )
    }
}
