import UIKit

enum TrackerConfigurationMode {
    case create(trackerType: TrackerType)
    case edit(tracker: Tracker)
}

final class TrackerConfigurationModel {
    
    // MARK: - Dependencies
    private let storage: StorageProtocol
    
    // MARK: - Data
    private let mode: TrackerConfigurationMode
    
    // MARK: - State
    private var inputText: String
    private var inputCategory: TrackerCategory?
    private var inputSchedule: Set<Weekday>
    private var inputColor: UIColor?
    private var inputEmoji: String
    private var completedDaysCount: Int?
    
    private var normalizedInputText: String {
        inputText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var editingTracker: Tracker? {
        guard case .edit(let tracker) = mode else { return nil }
        
        return tracker
    }
    
    // MARK: - Initialization
    init(
        mode: TrackerConfigurationMode,
        storage: StorageProtocol
    ) {
        self.mode = mode
        self.storage = storage
        
        switch mode {
        case .create:
            inputText = ""
            inputCategory = nil
            inputSchedule = []
            inputColor = nil
            inputEmoji = ""
            completedDaysCount = nil
            
        case .edit(let tracker):
            inputText = tracker.title
            inputSchedule = tracker.schedule
            inputColor = tracker.color
            inputEmoji = tracker.emoji
            
            do {
                inputCategory = try storage.fetchTrackerCategory(for: tracker)
            } catch {
                AppLogger.trackerConfigurationModel.failure(
                    "не удалось получить категорию для редактируемого трекера",
                    error: error
                )
                
                inputCategory = nil
            }
            
            do {
                completedDaysCount = try storage.fetchTrackerRecordsCount(for: tracker.id)
            } catch {
                AppLogger.trackerConfigurationModel.failure(
                    "не удалось получить количество выполнений редактируемого трекера",
                    error: error
                )
                
                completedDaysCount = 0
            }
        }
    }
    
    // MARK: - Public Methods
    func fetchTrackerType() -> TrackerType {
        switch mode {
        case .create(let trackerType):
            return trackerType
            
        case .edit(let tracker):
            return tracker.schedule.isEmpty ? .irregular : .regular
        }
    }
    
    func fetchInputText() -> String {
        inputText
    }
    
    func fetchInputCategory() -> TrackerCategory? {
        inputCategory
    }
    
    func fetchInputSchedule() -> Set<Weekday> {
        inputSchedule
    }
    
    func fetchInputColor() -> UIColor? {
        inputColor
    }
    
    func fetchInputEmoji() -> String {
        inputEmoji
    }
    
    func fetchCompletedDaysCount() -> Int? {
        completedDaysCount
    }
    
    func isEditingTracker() -> Bool {
        editingTracker != nil
    }
    
    func updateInputText(_ text: String) {
        inputText = text
    }
    
    func updateInputCategory(_ category: TrackerCategory) {
        inputCategory = category
    }
    
    func updateInputSchedule(_ schedule: Set<Weekday>) {
        inputSchedule = schedule
    }
    
    func updateInputColor(_ color: UIColor) {
        inputColor = color
    }
    
    func updateInputEmoji(_ emoji: String) {
        inputEmoji = emoji
    }
    
    func checkTrackerIsReadyForSaving() -> Bool {
        let trackerType = fetchTrackerType()
        
        guard trackerType == .irregular || (trackerType == .regular && !inputSchedule.isEmpty) else {
            return false
        }
        
        return !normalizedInputText.isEmpty
        && !inputEmoji.isEmpty
        && inputColor != nil
        && inputCategory != nil
    }
    
    func saveTracker() throws {
        guard
            let inputColor,
            let inputCategory
        else {
            return
        }
        
        if let editingTracker {
            let tracker = Tracker(
                id: editingTracker.id,
                title: normalizedInputText,
                color: inputColor,
                emoji: inputEmoji,
                schedule: inputSchedule,
                isPinned: editingTracker.isPinned
            )
            
            try storage.updateTracker(
                tracker,
                in: inputCategory
            )
            
        } else {
            let tracker = Tracker(
                title: normalizedInputText,
                color: inputColor,
                emoji: inputEmoji,
                schedule: inputSchedule
            )
            
            try storage.addTracker(
                tracker,
                to: inputCategory
            )
        }
    }
}
