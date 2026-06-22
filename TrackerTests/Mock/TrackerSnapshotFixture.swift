import Foundation
@testable import Tracker

enum TrackerSnapshotFixture {
    static let selectedDate = makeDate(
        year: 2026,
        month: 6,
        day: 15
    )
    
    static let runningTrackerID = UUID(
        uuidString: "11111111-1111-1111-1111-111111111111"
    )!
    
    static let readingTrackerID = UUID(
        uuidString: "22222222-2222-2222-2222-222222222222"
    )!
    
    static let filmTrackerID = UUID(
        uuidString: "33333333-3333-3333-3333-333333333333"
    )!
    
    static let runningTracker = Tracker(
        id: runningTrackerID,
        title: "Бег",
        color: TrackerColor.colors[0],
        emoji: TrackerEmoji.emojis[0],
        schedule: [.monday, .wednesday, .friday],
        isPinned: true
    )
    
    static let readingTracker = Tracker(
        id: readingTrackerID,
        title: "Читать книгу",
        color: TrackerColor.colors[1],
        emoji: TrackerEmoji.emojis[1],
        schedule: [.monday, .tuesday, .thursday]
    )
    
    static let filmTracker = Tracker(
        id: filmTrackerID,
        title: "Купить плёнку",
        color: TrackerColor.colors[2],
        emoji: TrackerEmoji.emojis[2],
        schedule: []
    )
    
    static let healthCategory = TrackerCategory(
        categoryID: UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!,
        title: "Здоровье",
        trackers: [
            runningTracker,
            readingTracker,
        ]
    )
    
    static let travelCategory = TrackerCategory(
        categoryID: UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!,
        title: "Путешествия",
        trackers: [
            filmTracker,
        ]
    )
    
    static let categories = [
        healthCategory,
        travelCategory,
    ]
    
    static let completedTrackers = [
        TrackerRecord(
            trackerID: runningTrackerID,
            date: selectedDate
        ),
    ]
    
    private static func makeDate(
        year: Int,
        month: Int,
        day: Int
    ) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        
        let components = DateComponents(
            calendar: calendar,
            timeZone: calendar.timeZone,
            year: year,
            month: month,
            day: day
        )
        
        guard let date = calendar.date(from: components) else {
            fatalError("❌ [TrackerSnapshotFixture] makeDate: Не удалось создать дату для snapshot-тестов")
        }
        
        return calendar.startOfDay(for: date)
    }
}
