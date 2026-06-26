import Foundation
import RswiftResources

final class TrackersViewModel {
    
    // MARK: - Types
    enum RenderMode {
        case stub
        case notFoundStub
        case content
    }
    
    struct RenderState: Equatable {
        let renderMode: RenderMode
        let isFiltersButtonHidden: Bool
        let isFilterActive: Bool
    }
    
    // MARK: - Binding
    var onSectionsStateChange: Binding<[TrackerSection]>?
    var onRenderStateChange: Binding<RenderState>?
    var onSelectedDateChange: Binding<Date>?
    var onTrackerTypeSelectionRequest: (() -> Void)?
    var onFiltersSelectionRequest: Binding<TrackerFilter>?
    var onTrackerEditingRequest: Binding<Tracker>?
    var onDeleteAlertRequest: Binding<AlertModel>?
    
    // MARK: - Dependencies
    private let model: TrackersModel
    
    // MARK: - State
    private var selectedDate: Date
    private var selectedFilter: TrackerFilter
    private var searchText = ""
    
    private var filteringResult: TrackersFilteringResult?
    private var renderState: RenderState?
    
    private var isFilterActive: Bool {
        selectedFilter == .completed || selectedFilter == .incomplete
    }
    
    private var hasSearchText: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    // MARK: - Initialization
    init(
        model: TrackersModel,
        selectedDate: Date = Calendar.current.startOfDay(for: Date()),
        selectedFilter: TrackerFilter = .all
    ) {
        self.model = model
        self.selectedDate = selectedDate
        self.selectedFilter = selectedFilter
        
        bindModel()
    }
    
    // MARK: - Public Methods
    func loadData() {
        model.loadData()
    }

    func fetchSelectedDate() -> Date {
        selectedDate
    }

    func didChangeSelectedDate(_ date: Date) {
        let newSelectedDate = Calendar.current.startOfDay(for: date)
        
        guard selectedDate != newSelectedDate else {
            return
        }
        
        selectedDate = newSelectedDate
        updateContentState()
    }

    func didChangeSearchText(_ text: String) {
        let normalizedSearchText = text.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard searchText != normalizedSearchText else {
            return
        }
        
        searchText = normalizedSearchText
        updateContentState()
    }

    func didSelectFilter(_ filter: TrackerFilter) {
        switch filter {
        case .today:
            let todayDate = Calendar.current.startOfDay(for: Date())
            let shouldUpdateContent = selectedDate != todayDate || selectedFilter != .all
            
            selectedDate = todayDate
            selectedFilter = .all
            
            onSelectedDateChange?(todayDate)
            
            guard shouldUpdateContent else {
                return
            }
            
            updateContentState()
            
        case .all, .completed, .incomplete:
            guard selectedFilter != filter else {
                return
            }
            
            selectedFilter = filter
            updateContentState()
        }
    }

    func didTapAddTrackerButton() {
        onTrackerTypeSelectionRequest?()
    }

    func didTapFiltersButton() {
        onFiltersSelectionRequest?(selectedFilter)
    }

    func didTapPin(for tracker: Tracker) {
        do {
            try model.toggleTrackerPin(tracker)
        } catch {
            AppLogger.trackersViewModel.failure(
                "не удалось изменить состояние закрепления трекера",
                error: error
            )
        }
    }

    func didTapCompleteButton(for tracker: Tracker) {
        guard canToggleTrackerCompletionOnSelectedDate() else {
            AppLogger.trackersViewModel.information(
                "попытка выполнить трекер на будущую дату"
            )
            
            return
        }
        
        do {
            try model.toggleTrackerCompletion(
                tracker,
                selectedDate: selectedDate
            )
        } catch {
            AppLogger.trackersViewModel.failure(
                "не удалось изменить запись о выполнении трекера",
                error: error
            )
        }
    }

    func didTapEdit(for tracker: Tracker) {
        onTrackerEditingRequest?(tracker)
    }

    func didTapDelete(for tracker: Tracker) {
        let alertModel = makeDeleteTrackerAlertModel(for: tracker)
        onDeleteAlertRequest?(alertModel)
    }

    func canToggleTrackerCompletionOnSelectedDate() -> Bool {
        selectedDate <= Calendar.current.startOfDay(for: Date())
    }

    func pinAnalyticsItem(for tracker: Tracker) -> AnalyticsServiceItem {
        tracker.isPinned ? .unpin : .pin
    }

    func completionAnalyticsItem(for tracker: Tracker) -> AnalyticsServiceItem? {
        guard canToggleTrackerCompletionOnSelectedDate() else {
            return nil
        }
        
        return isTrackerCompletedOnSelectedDate(tracker) ? .untrack : .track
    }

    func isTrackerCompletedOnSelectedDate(_ tracker: Tracker) -> Bool {
        filteringResult?.completedTrackerIDsOnSelectedDate.contains(tracker.id) ?? false
    }

    func completedDaysText(for tracker: Tracker) -> String {
        let completedDays = filteringResult?.completedDaysCountByTrackerID[tracker.id] ?? 0
        
        return R.string.localizable.numberOfDays(completedDays)
    }
    
    // MARK: - Model Binding
    private func bindModel() {
        model.onDataDidUpdate = { [weak self] in
            self?.updateContentState()
        }
    }
    
    // MARK: - Content State
    private func updateContentState() {
        let filteringResult = model.makeFilteringResult(
            selectedDate: selectedDate,
            selectedFilter: selectedFilter,
            searchText: searchText
        )
        
        self.filteringResult = filteringResult
        
        onSectionsStateChange?(filteringResult.sectionsToShow)
        updateRenderState(with: filteringResult)
    }
    
    private func updateRenderState(with filteringResult: TrackersFilteringResult) {
        let newRenderState = makeRenderState(from: filteringResult)
        
        guard renderState != newRenderState else {
            return
        }
        
        renderState = newRenderState
        onRenderStateChange?(newRenderState)
    }
    
    private func makeRenderState(
        from filteringResult: TrackersFilteringResult
    ) -> RenderState {
        let renderMode = makeRenderMode(from: filteringResult)
        
        return RenderState(
            renderMode: renderMode,
            isFiltersButtonHidden: shouldHideFiltersButton(
                renderMode: renderMode,
                hasTrackersOnSelectedDate: filteringResult.hasTrackersOnSelectedDate
            ),
            isFilterActive: isFilterActive
        )
    }
    
    private func makeRenderMode(
        from filteringResult: TrackersFilteringResult
    ) -> RenderMode {
        if !filteringResult.sectionsToShow.isEmpty {
            return .content
        }
        
        if isFilterActive || hasSearchText {
            return .notFoundStub
        }
        
        return .stub
    }
    
    // ТЗ просит ВСЕГДА скрывать кнопку "Фильтры" в дни,
    // когда нечего отслеживать.
    //
    // Это оказалось неудобно, если есть активный фильтр.
    // Чтобы сбросить фильтр, пользователю придется искать день,
    // когда есть что отслеживать.
    //
    // Поэтому если есть активный фильтр, то всегда показываем
    // кнопку "Фильтры" для возможности сброса.
    // Если активного фильтра нет и в текущую дату нечего отслеживать,
    // то кнопку скрываем.
    private func shouldHideFiltersButton(
        renderMode: RenderMode,
        hasTrackersOnSelectedDate: Bool
    ) -> Bool {
        switch renderMode {
        case .stub:
            return true
            
        case .notFoundStub:
            return !(isFilterActive || hasTrackersOnSelectedDate)
        
        case .content:
            return false
        }
    }
    
    // MARK: - Helpers
    private func deleteTracker(_ tracker: Tracker) {
        do {
            try model.deleteTracker(tracker)
        } catch {
            AppLogger.trackersViewModel.failure(
                "не удалось удалить трекер",
                error: error
            )
        }
    }
    
    private func makeDeleteTrackerAlertModel(for tracker: Tracker) -> AlertModel {
        AlertModel(
            title: R.string.localizable.trackersAlertDeleteConfirmTitle(),
            message: nil,
            destructiveButtonText: R.string.localizable.globalButtonDelete(),
            cancelButtonText: R.string.localizable.globalButtonCancel(),
            destructiveCompletion: { [weak self] in
                self?.deleteTracker(tracker)
            },
            cancelCompletion: nil
        )
    }
}
