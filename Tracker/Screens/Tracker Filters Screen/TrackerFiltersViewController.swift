import UIKit
import RswiftResources

final class TrackerFiltersViewController: UIViewController {
    
    // MARK: - Delegate
    weak var delegate: TrackerFiltersViewControllerDelegateProtocol?
    
    // MARK: - Dependencies
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - Child View Controllers
    private lazy var tableViewController = TableViewController(
        renderMode: .trackerFiltersViewController,
        titles: filters.map { $0.title }
    )
    
    // MARK: - UI Elements
    private lazy var titleLabel = UILabel()
    private lazy var scrollView = UIScrollView()
    
    // MARK: - Data
    private let filters = TrackerFilter.allCases
    
    // MARK: - State
    private let selectedFilter: TrackerFilter
    
    // MARK: - Initialization
    init(
        selectedFilter: TrackerFilter,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.selectedFilter = selectedFilter
        self.analyticsService = analyticsService
        
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableViewController.delegate = self
        
        setupView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        analyticsService.report(event: .open, screen: .trackerFilters)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .trackerFilters)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .ypWhite
        
        setupTitleLabel()
        setupScrollView()
        setupTableViewController()
    }
    
    private func setupTitleLabel() {
        titleLabel.text = R.string.localizable.trackerFiltersTitle()
        titleLabel.textColor = .ypBlack
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        
        view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 26
            ),
            titleLabel.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
        ])
    }
    
    private func setupScrollView() {
        scrollView.backgroundColor = .ypWhite
        scrollView.showsVerticalScrollIndicator = false
        
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.contentInset = UIEdgeInsets(
            top: 24,
            left: 0,
            bottom: 0,
            right: 0
        )
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 14
            ),
            scrollView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -16
            ),
        ])
    }
    
    private func setupTableViewController() {
        addChild(tableViewController)
        scrollView.addSubview(tableViewController.view)
        
        tableViewController.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            tableViewController.view.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor
            ),
            tableViewController.view.leadingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.leadingAnchor
            ),
            tableViewController.view.trailingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.trailingAnchor
            ),
            tableViewController.view.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor
            ),
            tableViewController.view.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor
            ),
        ])
        
        tableViewController.didMove(toParent: self)
        
        switch selectedFilter {
        case .all, .today:
            return
        
        case .completed, .incomplete:
            let selectedIndex = filters.firstIndex(of: selectedFilter)
            tableViewController.setSelectedIndex(for: selectedIndex)
        }
    }
    
    // MARK: - Navigation
    private func closeScreen() {
        self.dismiss(animated: true)
    }
}

// MARK: - TableViewControllerDelegateProtocol
extension TrackerFiltersViewController: TableViewControllerDelegateProtocol {
    
    func didSelectRowAt(_ index: Int) {
        analyticsService.report(event: .click, screen: .trackerFilters, item: .select)
        
        guard filters.indices.contains(index) else {
            AppLogger.trackerFiltersViewController.failure(
                "не удалось получить index для массива filters"
            )
            
            return
        }
        
        let filter = filters[index]
        delegate?.didSelectFilter(filter)
        closeScreen()
    }
    
    func didTapEdit(at index: Int) { }
    func didTapDelete(at index: Int) { }
    func didChangeSwitcherValueAt(row: Int, newValue: Bool) { }
}
