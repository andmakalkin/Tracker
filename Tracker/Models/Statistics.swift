import Foundation

struct Statistics {
    let bestPeriod: Int
    let perfectDays: Int
    let completedTrackers: Int
    let averageValue: Int
    
    var isEmpty: Bool {
        bestPeriod == 0
            && perfectDays == 0
            && completedTrackers == 0
            && averageValue == 0
    }
}
