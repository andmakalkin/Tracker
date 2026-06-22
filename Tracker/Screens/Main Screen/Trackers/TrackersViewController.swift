import UIKit
import RswiftResources

final class TrackersViewController: UIViewController {

    // MARK: - Dependencies
    private let viewModel: TrackersViewModel
    private let screenFactory: TrackersScreenFactoryProtocol
    private let alertPresenter: AlertPresenterProtocol
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - Child View Controllers
    private let searchTextFieldViewController = SearchTextFieldViewController()
    private let collectionViewController = CollectionViewController()
    
    // MARK: - UI Elements
    private lazy var addingTrackerButton = UIButton(type: .custom)
    private lazy var datePicker = UIDatePicker()
    private lazy var titleLabel = UILabel()

    private lazy var containerView = UIView()

    private lazy var stubStackView = UIStackView()
    private lazy var stubImageView = UIImageView()
    private lazy var stubTextLabel = UILabel()

    private lazy var filtersButton = UIButton(type: .custom)
    
    // MARK: - Initialization
    init(
        viewModel: TrackersViewModel,
        screenFactory: TrackersScreenFactoryProtocol,
        alertPresenter: AlertPresenterProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.viewModel = viewModel
        self.screenFactory = screenFactory
        self.alertPresenter = alertPresenter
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
        
        searchTextFieldViewController.delegate = self
        collectionViewController.delegate = self
        
        setupView()
        bind()
        viewModel.loadData()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        analyticsService.report(event: .open, screen: .trackers)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .trackers)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .ypWhite
        
        setupAddTrackerButton()
        setupDatePicker()
        setupTitleLabel()
        addAndSetupSearchTextFieldController()
        setupContainerView()
        addAndSetupCollectionViewController()
        setupStubStackView()
        setupFiltersButton()
        setupTapGesture()
    }
    
    private func setupAddTrackerButton() {
        addingTrackerButton.addTarget(
            self,
            action: #selector(didTapAddTrackerButton),
            for: .touchUpInside
        )
        
        addingTrackerButton.tintColor = .ypBlack
        addingTrackerButton.setImage(
            UIImage(resource: .plus).withRenderingMode(.alwaysTemplate),
            for: .normal
        )
        
        view.addSubview(addingTrackerButton)
        addingTrackerButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            addingTrackerButton.widthAnchor.constraint(
                equalToConstant: 42
            ),
            addingTrackerButton.heightAnchor.constraint(
                equalToConstant: 42
            ),
            addingTrackerButton.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 1
            ),
            addingTrackerButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 6
            ),
        ])
    }
    
    private func setupDatePicker() {
        datePicker.addTarget(
            self,
            action: #selector(didChangeDatePickerValue),
            for: .valueChanged
        )
        
        datePicker.date = viewModel.fetchSelectedDate()
        datePicker.preferredDatePickerStyle = .compact
        datePicker.datePickerMode = .date
        
        datePicker.setContentHuggingPriority(
            .required,
            for: .horizontal
        )
        datePicker.setContentCompressionResistancePriority(
            .required,
            for: .horizontal
        )
        
        view.addSubview(datePicker)
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            datePicker.centerYAnchor.constraint(
                equalTo: addingTrackerButton.centerYAnchor
            ),
            datePicker.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ),
        ])
    }
    
    private func setupTitleLabel() {
        titleLabel.text = R.string.localizable.trackersTitle()
        titleLabel.textColor = .ypBlack
        titleLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        
        view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: addingTrackerButton.bottomAnchor,
                constant: 1
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),
        ])
    }
    
    private func addAndSetupSearchTextFieldController() {
        addChild(searchTextFieldViewController)
        
        guard let searchTextField = searchTextFieldViewController.view else { return }
        
        view.addSubview(searchTextField)
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            searchTextField.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 7
            ),
            searchTextField.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),
            searchTextField.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -16
            ),
            searchTextField.heightAnchor.constraint(
                equalToConstant: 36
            ),
        ])
        
        searchTextFieldViewController.didMove(toParent: self)
    }
    
    private func setupContainerView() {
        containerView.backgroundColor = .clear
        
        view.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(
                equalTo: searchTextFieldViewController.view.bottomAnchor,
                constant: 10
            ),
            containerView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),
            containerView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            containerView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
        ])
    }
    
    private func addAndSetupCollectionViewController() {
        addChild(collectionViewController)
        
        collectionViewController.sectionsToShow = []
        
        guard let collectionView = collectionViewController.view else { return }
        
        containerView.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(
                equalTo: containerView.topAnchor
            ),
            collectionView.bottomAnchor.constraint(
                equalTo: containerView.bottomAnchor
            ),
            collectionView.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor
            ),
            collectionView.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor
            ),
        ])
        
        collectionViewController.didMove(toParent: self)
    }
    
    private func setupStubStackView() {
        stubTextLabel.textColor = .ypBlack
        stubTextLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        
        stubStackView.axis = .vertical
        stubStackView.alignment = .center
        stubStackView.distribution = .fill
        stubStackView.spacing = 8
        stubStackView.backgroundColor = .clear
        
        stubStackView.addArrangedSubview(stubImageView)
        stubStackView.addArrangedSubview(stubTextLabel)
        
        containerView.addSubview(stubStackView)
        stubStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stubStackView.centerXAnchor.constraint(
                equalTo: containerView.centerXAnchor
            ),
            stubStackView.centerYAnchor.constraint(
                equalTo: containerView.centerYAnchor
            ),
            stubImageView.widthAnchor.constraint(
                equalToConstant: 80
            ),
            stubImageView.heightAnchor.constraint(
                equalToConstant: 80
            ),
        ])
    }
    
    private func setupFiltersButton() {
        filtersButton.addTarget(
            self,
            action: #selector(didTapFiltersButton),
            for: .touchUpInside
        )
        
        filtersButton.overrideUserInterfaceStyle = .light
        filtersButton.setTitle(R.string.localizable.trackersButtonFilters(), for: .normal)
        filtersButton.setTitleColor(.ypWhite, for: .normal)
        filtersButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        filtersButton.backgroundColor = .ypBlue
        
        filtersButton.layer.cornerRadius = 16
        filtersButton.layer.masksToBounds = true
        
        view.addSubview(filtersButton)
        filtersButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            filtersButton.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            filtersButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -16
            ),
            filtersButton.widthAnchor.constraint(
                equalToConstant: 114
            ),
            filtersButton.heightAnchor.constraint(
                equalToConstant: 50
            ),
        ])
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(hideKeyboard)
        )
        
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    @objc private func didTapAddTrackerButton() {
        analyticsService.report(event: .click, screen: .trackers, item: .addTrack)
        viewModel.didTapAddTrackerButton()
    }
    
    @objc private func didTapFiltersButton() {
        analyticsService.report(event: .click, screen: .trackers, item: .filter)
        viewModel.didTapFiltersButton()
    }
    
    @objc private func didChangeDatePickerValue() {
        analyticsService.report(event: .click, screen: .trackers, item: .date)
        viewModel.didChangeSelectedDate(datePicker.date)
    }
    
    @objc private func hideKeyboard() {
        searchTextFieldViewController.hideKeyboard()
    }
    
    // MARK: - Navigation
    private func showTrackerTypeSelectionScreen() {
        let viewController = screenFactory.makeTrackerTypeSelectionScreen()
        present(viewController, animated: true)
    }

    private func showTrackerConfigurationScreen(for tracker: Tracker) {
        let viewController = screenFactory.makeTrackerConfigurationScreen(
            for: tracker
        )
        
        present(viewController, animated: true)
    }

    private func showTrackerFiltersScreen(selectedFilter: TrackerFilter) {
        let viewController = screenFactory.makeTrackerFiltersScreen(
            selectedFilter: selectedFilter,
            delegate: self
        )
        
        present(viewController, animated: true)
    }
    
    // MARK: - Binding
    private func bind() {
        viewModel.onSectionsStateChange = { [weak self] sections in
            self?.collectionViewController.sectionsToShow = sections
            self?.collectionViewController.reloadCollectionView()
        }
        
        viewModel.onRenderStateChange = { [weak self] renderState in
            self?.render(for: renderState)
        }
        
        viewModel.onSelectedDateChange = { [weak self] date in
            self?.datePicker.setDate(date, animated: false)
        }
        
        viewModel.onTrackerTypeSelectionRequest = { [weak self] in
            self?.showTrackerTypeSelectionScreen()
        }
        
        viewModel.onFiltersSelectionRequest = { [weak self] selectedFilter in
            self?.showTrackerFiltersScreen(selectedFilter: selectedFilter)
        }
        
        viewModel.onTrackerEditingRequest = { [weak self] tracker in
            self?.showTrackerConfigurationScreen(for: tracker)
        }
        
        viewModel.onDeleteAlertRequest = { [weak self] alertModel in
            guard let self else { return }
            
            alertPresenter.show(
                in: self,
                model: alertModel
            )
        }
    }
    
    // MARK: - Content State
    private func render(for state: TrackersViewModel.RenderState) {
        updateFiltersButtonColor(isFilterActive: state.isFilterActive)
        filtersButton.isHidden = state.isFiltersButtonHidden
        
        switch state.renderMode {
        case .stub:
            collectionViewController.view.isHidden = true
            stubStackView.isHidden = false
            
            stubTextLabel.text = R.string.localizable.trackersStubLabel()
            stubImageView.image = UIImage(resource: .stubTrackers)
            
        case .notFoundStub:
            collectionViewController.view.isHidden = true
            stubStackView.isHidden = false
            
            stubTextLabel.text = R.string.localizable.trackersSearchStubLabel()
            stubImageView.image = UIImage(resource: .stubSearch)
            
        case .content:
            stubStackView.isHidden = true
            collectionViewController.view.isHidden = false
        }
    }
    
    private func updateFiltersButtonColor(isFilterActive: Bool) {
        filtersButton.backgroundColor = isFilterActive ? .ypRed : .ypBlue
    }
}

// MARK: - CollectionViewControllerDelegateProtocol
extension TrackersViewController: CollectionViewControllerDelegateProtocol {
    
    func didTapPin(tracker: Tracker) {
        analyticsService.report(
            event: .click,
            screen: .trackers,
            item: viewModel.pinAnalyticsItem(for: tracker)
        )
        
        viewModel.didTapPin(for: tracker)
    }
    
    func didTapEdit(tracker: Tracker) {
        analyticsService.report(event: .click, screen: .trackers, item: .edit)
        viewModel.didTapEdit(for: tracker)
    }
    
    func didTapDelete(tracker: Tracker) {
        analyticsService.report(event: .click, screen: .trackers, item: .delete)
        viewModel.didTapDelete(for: tracker)
    }
    
    func isTrackerCompletedOnSelectedDate(_ tracker: Tracker) -> Bool {
        viewModel.isTrackerCompletedOnSelectedDate(tracker)
    }

    func completedDaysText(for tracker: Tracker) -> String {
        viewModel.completedDaysText(for: tracker)
    }
    
    func completeButtonDidTap(tracker: Tracker) {
        if let analyticsItem = viewModel.completionAnalyticsItem(for: tracker) {
            analyticsService.report(
                event: .click,
                screen: .trackers,
                item: analyticsItem
            )
        }
        
        viewModel.didTapCompleteButton(for: tracker)
    }
}

// MARK: - SearchTextFieldViewControllerDelegateProtocol
extension TrackersViewController: SearchTextFieldViewControllerDelegateProtocol {
    
    func didChangeInputText(_ text: String) {
        viewModel.didChangeSearchText(text)
    }
}

// MARK: - TrackerFiltersViewControllerDelegateProtocol
extension TrackersViewController: TrackerFiltersViewControllerDelegateProtocol {
    
    func didSelectFilter(_ filter: TrackerFilter) {
        viewModel.didSelectFilter(filter)
    }
}
