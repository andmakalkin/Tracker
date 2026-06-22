import Foundation
import RswiftResources

final class CategorySelectionViewModel {
     
    // MARK: - Binding
    var onCategoriesStateChange: Binding<[TrackerCategory]>?
    var onEmptyStateChange: Binding<Bool>?
    var onSelectedIndexChange: Binding<Int?>?
    
    // MARK: - Dependencies
    private let model: CategorySelectionModel
    
    // MARK: - State
    private var categories: [TrackerCategory] = []
    private var selectedCategory: TrackerCategory?
    
    // MARK: - Initialization
    init(
        selectedCategory: TrackerCategory?,
        model: CategorySelectionModel
    ) {
        self.selectedCategory = selectedCategory
        self.model = model
        
        self.model.onDataDidUpdate = { [weak self] in
            self?.loadData()
        }
    }
    
    // MARK: - Public Methods
    func loadData() {
        categories = model.fetchCategories()
        
        let selectedIndex = categories.firstIndex {
            $0.categoryID == selectedCategory?.categoryID
        }
        
        onCategoriesStateChange?(categories)
        onEmptyStateChange?(categories.isEmpty)
        onSelectedIndexChange?(selectedIndex)
    }
    
    func category(at index: Int) -> TrackerCategory? {
        guard categories.indices.contains(index) else {
            return nil
        }

        return categories[index]
    }

    func didSelectCategory(at index: Int) -> TrackerCategory? {
        guard let category = category(at: index) else {
            return nil
        }
        
        selectedCategory = category
        
        return category
    }
    
    func makeDeleteCategoryAlertModel(at index: Int) -> AlertModel? {
        guard let category = category(at: index) else {
            return nil
        }
        
        return AlertModel(
            title: R.string.localizable.categorySelectionAlertDeleteConfirmTitle(),
            message: nil,
            destructiveButtonText: R.string.localizable.globalButtonDelete(),
            cancelButtonText: R.string.localizable.globalButtonCancel(),
            destructiveCompletion: { [weak self] in
                self?.deleteCategory(category)
            },
            cancelCompletion: nil
        )
    }
    
    // MARK: - Data Updates
    private func deleteCategory(_ category: TrackerCategory) {
        if selectedCategory?.categoryID == category.categoryID {
            selectedCategory = nil
        }
        
        model.deleteCategory(category)
    }
}
