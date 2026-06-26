import UIKit
import RswiftResources

final class TrackerConfigurationViewModel {
    
    // MARK: - Types
    private enum TableRow {
        case category
        case schedule
    }
    
    // MARK: - Binding
    var onTableStateChange: Binding<[(String, String?)]>?
    var onSaveButtonStateChange: Binding<Bool>?
    var onCategorySelectionRequest: Binding<TrackerCategory?>?
    var onScheduleSelectionRequest: Binding<Set<Weekday>>?
    var onCloseScreen: (() -> Void)?
    
    // MARK: - Dependencies
    private let model: TrackerConfigurationModel
    
    // MARK: - Data
    private var tableRows: [TableRow] {
        switch model.fetchTrackerType() {
        case .regular:
            return [.category, .schedule]
            
        case .irregular:
            return [.category]
        }
    }
    
    // MARK: - State
    private var isSaveButtonEnabled: Bool?
    
    // MARK: - Initialization
    init(model: TrackerConfigurationModel) {
        self.model = model
    }
    
    // MARK: - Public Methods
    func loadData() {
        updateTableState()
        updateSaveButtonState()
    }
    
    func fetchInputText() -> String {
        model.fetchInputText()
    }
    
    func fetchSelectedEmojiIndex() -> Int? {
        TrackerEmoji.emojis.firstIndex(of: model.fetchInputEmoji())
    }
    
    func fetchSelectedColorIndex() -> Int? {
        TrackerColor.colors.firstIndex {
            guard let inputColor = model.fetchInputColor() else { return false }
            return $0.cgColor == inputColor.cgColor
        }
    }
    
    func fetchTitleLabelText() -> String {
        switch (model.fetchTrackerType(), model.isEditingTracker()) {
        case (.regular, false):
            return R.string.localizable.trackerConfigurationTitleNewRegular()
        case (.irregular, false):
            return R.string.localizable.trackerConfigurationTitleNewIrregular()
        case (.regular, true):
            return R.string.localizable.trackerConfigurationTitleEditRegular()
        case (.irregular, true):
            return R.string.localizable.trackerConfigurationTitleEditIrregular()
        }
    }
    
    func fetchCounterLabelText() -> String? {
        guard let completedDaysCount = model.fetchCompletedDaysCount() else {
            return nil
        }
        
        return R.string.localizable.numberOfDays(completedDaysCount)
    }
    
    func fetchSaveButtonText() -> String {
        model.isEditingTracker()
        ? R.string.localizable.trackerConfigurationButtonSave()
        : R.string.localizable.trackerConfigurationButtonCreate()
    }
    
    func fetchTableTitlesAndDescriptions() -> [(String, String?)] {
        tableRows.map { row in
            switch row {
            case .category:
                return (
                    R.string.localizable.trackerConfigurationCellCategory(),
                    model.fetchInputCategory()?.title
                )
                
            case .schedule:
                return (
                    R.string.localizable.trackerConfigurationCellSchedule(),
                    makeScheduleLabelText()
                )
            }
        }
    }
    
    func didChangeInputText(_ text: String) {
        model.updateInputText(text)
        updateSaveButtonState()
    }
    
    func didSelectCategory(_ category: TrackerCategory) {
        model.updateInputCategory(category)
        updateTableState()
        updateSaveButtonState()
    }
    
    func didSelectSchedule(_ schedule: Set<Weekday>) {
        model.updateInputSchedule(schedule)
        updateTableState()
        updateSaveButtonState()
    }
    
    func didSelectEmoji(_ emoji: String) {
        model.updateInputEmoji(emoji)
        updateSaveButtonState()
    }
    
    func didSelectColor(_ color: UIColor) {
        model.updateInputColor(color)
        updateSaveButtonState()
    }
    
    func didSelectRowAt(_ index: Int) {
        guard tableRows.indices.contains(index) else { return }
        
        switch tableRows[index] {
        case .category:
            onCategorySelectionRequest?(model.fetchInputCategory())
            
        case .schedule:
            onScheduleSelectionRequest?(model.fetchInputSchedule())
        }
    }
    
    func didTapCancelButton() {
        onCloseScreen?()
    }
    
    func didTapSaveButton() {
        do {
            try model.saveTracker()
            onCloseScreen?()
        } catch {
            AppLogger.trackerConfigurationViewModel.failure(
                "не удалось сохранить трекер",
                error: error
            )
        }
    }
    
    // MARK: - Content State
    private func updateTableState() {
        onTableStateChange?(fetchTableTitlesAndDescriptions())
    }
    
    private func updateSaveButtonState() {
        let newState = model.checkTrackerIsReadyForSaving()
        
        guard isSaveButtonEnabled != newState else { return }
        
        isSaveButtonEnabled = newState
        onSaveButtonStateChange?(newState)
    }
    
    // MARK: - Helpers
    private func fetchTrackerType() -> TrackerType {
        model.fetchTrackerType()
    }
    
    private func fetchInputCategory() -> TrackerCategory? {
        model.fetchInputCategory()
    }
    
    private func fetchInputSchedule() -> Set<Weekday> {
        model.fetchInputSchedule()
    }
    
    private func makeScheduleLabelText() -> String? {
        let trackerType = model.fetchTrackerType()
        let schedule = model.fetchInputSchedule()
        
        if trackerType == .irregular || (trackerType == .regular && schedule.isEmpty) {
            return nil
        }
        
        if schedule.count == 7 {
            return R.string.localizable.globalDayDaily()
        }
        
        let week = Weekday.allCases
        var sortedScheduleString = [String]()
        
        week.forEach {
            if schedule.contains($0) {
                sortedScheduleString.append($0.shortName)
            }
        }
        
        return sortedScheduleString.joined(separator: ", ")
    }
}
