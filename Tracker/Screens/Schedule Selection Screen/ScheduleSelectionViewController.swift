import UIKit
import RswiftResources

final class ScheduleSelectionViewController: UIViewController {
     
    // MARK: - Delegate
    weak var delegate: ScheduleSelectionViewControllerDelegateProtocol?
    
    // MARK: - Dependencies
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - Child View Controllers
    private lazy var tableViewController = TableViewController(
        renderMode: .scheduleSelectionViewController,
        titles: weekdays,
        switchStates: convertScheduleToSwitchStates()
    )
    
    // MARK: - UI Elements
    private lazy var titleLabel = UILabel()
    private lazy var scrollView = UIScrollView()
    private lazy var doneButton = UIButton(type: .custom)
    
    // MARK: - Data
    private let weekdays: [String] = Weekday.allCases.map { $0.fullName }
    
    // MARK: - State
    private var schedule: Set<Weekday> = []
    
    // MARK: - Initialization
    init(
        schedule: Set<Weekday>,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.schedule = schedule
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
        
        analyticsService.report(event: .open, screen: .scheduleSelection)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .scheduleSelection)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .ypWhite
        
        setupTitleLabel()
        setupDoneButton()
        setupScrollView()
        addChildController(tableViewController)
    }
    
    private func setupTitleLabel() {
        titleLabel.text = R.string.localizable.scheduleSelectionTitle()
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
    
    private func setupDoneButton() {
        doneButton.addTarget(
            self,
            action: #selector(doneButtonDidTap),
            for: .touchUpInside
        )
        
        doneButton.setTitle(R.string.localizable.scheduleSelectionButtonDone(), for: .normal)
        doneButton.setTitleColor(.ypWhite, for: .normal)
        doneButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        doneButton.backgroundColor = .ypBlack
        doneButton.layer.cornerRadius = 16
        doneButton.layer.masksToBounds = true
        
        view.addSubview(doneButton)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            doneButton.heightAnchor.constraint(
                equalToConstant: 60
            ),
            doneButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -16
            ),
            doneButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            doneButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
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
                equalTo: doneButton.topAnchor,
                constant: -24
            ),
        ])
    }
    
    private func addChildController(_ child: UIViewController) {
        addChild(child)
        scrollView.addSubview(child.view)
        
        child.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            child.view.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor
            ),
            child.view.leadingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.leadingAnchor
            ),
            child.view.trailingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.trailingAnchor
            ),
            child.view.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor
            ),
            child.view.widthAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.widthAnchor
            ),
        ])
        
        child.didMove(toParent: self)
    }
    
    // MARK: - Actions
    @objc private func doneButtonDidTap() {
        analyticsService.report(event: .click, screen: .scheduleSelection, item: .done)
        delegate?.didSelectSchedule(schedule)
        closeScreen()
    }
    
    // MARK: - Navigation
    private func closeScreen() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Helpers
    private func convertScheduleToSwitchStates() -> [Bool] {
        Weekday.allCases.map { schedule.contains($0) }
    }
}

// MARK: - TableViewControllerDelegateProtocol
extension ScheduleSelectionViewController: TableViewControllerDelegateProtocol {
    
    func didChangeSwitcherValueAt(row: Int, newValue: Bool) {
        analyticsService.report(event: .click, screen: .scheduleSelection, item: .switcher)
        
        let weekday = Weekday.allCases[row]
        
        switch newValue {
        case true:
            schedule.insert(weekday)
        case false:
            schedule.remove(weekday)
        }
    }
    
    func didSelectRowAt(_ index: Int) { }
    func didTapEdit(at index: Int) { }
    func didTapDelete(at index: Int) { }
}
