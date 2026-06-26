import UIKit
import RswiftResources

final class TrackerConfigurationViewController: UIViewController {

    // MARK: - Dependencies
    private let viewModel: TrackerConfigurationViewModel
    private let screenFactory: TrackerConfigurationScreenFactoryProtocol
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - Child View Controllers
    private lazy var textInputViewController = TextFieldViewController(
        placeholderText: R.string.localizable.trackerConfigurationTextfieldPlaceholder(),
        text: viewModel.fetchInputText()
    )
    
    private lazy var tableViewController = TableViewController(
        renderMode: .trackerConfigurationViewController,
        titlesAndDescriptions: viewModel.fetchTableTitlesAndDescriptions()
    )
    
    private lazy var emojiViewController = TrackerAttributesCollectionViewController(
        emojis: TrackerEmoji.emojis,
        selectedIndex: viewModel.fetchSelectedEmojiIndex()
    )
    
    private lazy var colorViewController = TrackerAttributesCollectionViewController(
        colors: TrackerColor.colors,
        selectedIndex: viewModel.fetchSelectedColorIndex()
    )
    
    // MARK: - UI Elements
    private lazy var titleLabel = UILabel()
    
    private lazy var scrollView = UIScrollView()
    private lazy var contentStackView = UIStackView()
    
    private lazy var counterLabel = UILabel()
    
    private lazy var emojiLabelContainerView = UIView()
    private lazy var emojiLabel = UILabel()
    
    private lazy var colorLabelContainerView = UIView()
    private lazy var colorLabel = UILabel()
    
    private lazy var bottomButtonsStackView = UIStackView()
    private lazy var saveButton = UIButton(type: .custom)
    private lazy var cancelButton = UIButton(type: .custom)
    
    // MARK: - Initialization
    init(
        trackerType: TrackerType,
        screenFactory: TrackerConfigurationScreenFactoryProtocol,
        storage: StorageProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        let model = TrackerConfigurationModel(
            mode: .create(trackerType: trackerType),
            storage: storage
        )
        
        self.viewModel = TrackerConfigurationViewModel(model: model)
        self.screenFactory = screenFactory
        self.analyticsService = analyticsService
        
        super.init(nibName: nil, bundle: nil)
    }
    
    init(
        tracker: Tracker,
        screenFactory: TrackerConfigurationScreenFactoryProtocol,
        storage: StorageProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        let model = TrackerConfigurationModel(
            mode: .edit(tracker: tracker),
            storage: storage
        )
        
        self.viewModel = TrackerConfigurationViewModel(model: model)
        self.screenFactory = screenFactory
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
        textInputViewController.delegate = self
        emojiViewController.delegate = self
        colorViewController.delegate = self
        
        setupView()
        setupTapGesture()
        bind()
        viewModel.loadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        analyticsService.report(event: .open, screen: .trackerConfiguration)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .trackerConfiguration)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .ypWhite
        
        setupTitleLabel()
        
        setupBottomButtonsStackView()
        setupCancelButton()
        setupSaveButton()
        
        setupScrollView()
        setupContentStackView()
        
        setupCounterLabel()
        
        setupTitleInputViewController()
        setupTableViewController()
        
        setupEmojiLabelContainerView()
        setupEmojiLabel()
        setupEmojiViewController()
        
        setupColorLabelContainerView()
        setupColorLabel()
        setupColorViewController()
    }
    
    private func setupTitleLabel() {
        titleLabel.text = viewModel.fetchTitleLabelText()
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
    
    private func setupBottomButtonsStackView() {
        bottomButtonsStackView.axis = .horizontal
        bottomButtonsStackView.spacing = 8
        bottomButtonsStackView.alignment = .fill
        bottomButtonsStackView.distribution = .fillEqually
        
        view.addSubview(bottomButtonsStackView)
        bottomButtonsStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            bottomButtonsStackView.heightAnchor.constraint(
                equalToConstant: 60
            ),
            bottomButtonsStackView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -16
            ),
            bottomButtonsStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            bottomButtonsStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),
        ])
    }
    
    private func setupCancelButton() {
        cancelButton.addTarget(
            self,
            action: #selector(cancelButtonDidTap),
            for: .touchUpInside
        )
        
        cancelButton.setTitle(R.string.localizable.globalButtonCancel(), for: .normal)
        cancelButton.setTitleColor(.ypRed, for: .normal)
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        cancelButton.backgroundColor = .clear
        
        cancelButton.layer.borderColor = UIColor(resource: .ypRed).cgColor
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.cornerRadius = 16
        cancelButton.layer.masksToBounds = true
        
        bottomButtonsStackView.addArrangedSubview(cancelButton)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupSaveButton() {
        saveButton.addTarget(
            self,
            action: #selector(saveButtonDidTap),
            for: .touchUpInside
        )
        
        saveButton.setTitle(viewModel.fetchSaveButtonText(), for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        
        saveButton.layer.cornerRadius = 16
        saveButton.layer.masksToBounds = true
        
        bottomButtonsStackView.addArrangedSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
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
                equalTo: view.leadingAnchor
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: bottomButtonsStackView.topAnchor,
                constant: -16
            ),
        ])
    }
    
    private func setupContentStackView() {
        contentStackView.axis = .vertical
        contentStackView.spacing = 0
        
        scrollView.addSubview(contentStackView)
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            contentStackView.topAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.topAnchor
            ),
            contentStackView.leadingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.leadingAnchor,
                constant: 16
            ),
            
            contentStackView.trailingAnchor.constraint(
                equalTo: scrollView.frameLayoutGuide.trailingAnchor,
                constant: -16
            ),
            contentStackView.bottomAnchor.constraint(
                equalTo: scrollView.contentLayoutGuide.bottomAnchor
            ),
        ])
    }
    
    private func setupCounterLabel() {
        guard let counterLabelText = viewModel.fetchCounterLabelText() else { return }
        
        counterLabel.text = counterLabelText
        counterLabel.textColor = .ypBlack
        counterLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        counterLabel.backgroundColor = .clear
        counterLabel.textAlignment = .center
        
        contentStackView.addArrangedSubview(counterLabel)
        contentStackView.setCustomSpacing(
            40,
            after: counterLabel
        )
    }
    
    private func setupTitleInputViewController() {
        addToStackViewChildController(textInputViewController)
    }
    
    private func setupTableViewController() {
        contentStackView.setCustomSpacing(
            24,
            after: textInputViewController.view
        )
        addToStackViewChildController(tableViewController)
    }
    
    private func setupEmojiLabelContainerView() {
        contentStackView.setCustomSpacing(
            32,
            after: tableViewController.view
        )
        
        contentStackView.addArrangedSubview(emojiLabelContainerView)
        emojiLabelContainerView.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupEmojiLabel() {
        emojiLabel.text = R.string.localizable.trackerConfigurationLabelEmoji()
        emojiLabel.textColor = .ypBlack
        emojiLabel.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        
        emojiLabelContainerView.addSubview(emojiLabel)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            emojiLabel.topAnchor.constraint(
                equalTo: emojiLabelContainerView.topAnchor
            ),
            emojiLabel.leadingAnchor.constraint(
                equalTo: emojiLabelContainerView.leadingAnchor,
                constant: 12
            ),
            emojiLabel.bottomAnchor.constraint(
                equalTo: emojiLabelContainerView.bottomAnchor
            ),
        ])
    }
    
    private func setupEmojiViewController() {
        addToStackViewChildController(emojiViewController)
    }
    
    private func setupColorLabelContainerView() {
        contentStackView.setCustomSpacing(
            16,
            after: emojiViewController.view
        )
        
        contentStackView.addArrangedSubview(colorLabelContainerView)
        colorLabelContainerView.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private func setupColorLabel() {
        colorLabel.text = R.string.localizable.trackerConfigurationLabelColor()
        colorLabel.textColor = .ypBlack
        colorLabel.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        
        colorLabelContainerView.addSubview(colorLabel)
        colorLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            colorLabel.topAnchor.constraint(
                equalTo: colorLabelContainerView.topAnchor
            ),
            colorLabel.leadingAnchor.constraint(
                equalTo: colorLabelContainerView.leadingAnchor,
                constant: 12
            ),
            colorLabel.bottomAnchor.constraint(
                equalTo: colorLabelContainerView.bottomAnchor
            ),
        ])
    }
    
    private func setupColorViewController() {
        addToStackViewChildController(colorViewController)
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(hideKeyboard)
        )
        
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    private func addToStackViewChildController(_ child: UIViewController) {
        addChild(child)
        contentStackView.addArrangedSubview(child.view)
        
        child.view.translatesAutoresizingMaskIntoConstraints = false
        child.didMove(toParent: self)
    }
    
    // MARK: - Actions
    @objc private func cancelButtonDidTap() {
        analyticsService.report(event: .click, screen: .trackerConfiguration, item: .cancel)
        viewModel.didTapCancelButton()
    }
    
    @objc private func saveButtonDidTap() {
        analyticsService.report(event: .click, screen: .trackerConfiguration, item: .save)
        viewModel.didTapSaveButton()
    }
    
    @objc private func hideKeyboard() {
        textInputViewController.finishInputEditing()
    }
    
    // MARK: - Navigation
    private func closeScreen() {
        dismiss(animated: true)
    }
    
    private func showScheduleSelectionScreen(schedule: Set<Weekday>) {
        let viewController = screenFactory.makeScheduleSelectionScreen(
            schedule: schedule,
            delegate: self
        )
        
        navigationController?.pushViewController(
            viewController,
            animated: true
        )
    }

    private func showCategorySelectionScreen(selectedCategory: TrackerCategory?) {
        let viewController = screenFactory.makeCategorySelectionScreen(
            selectedCategory: selectedCategory,
            delegate: self
        )
        
        navigationController?.pushViewController(
            viewController,
            animated: true
        )
    }
    
    // MARK: - Binding
    private func bind() {
        viewModel.onTableStateChange = { [weak self] tableState in
            self?.tableViewController.titlesAndDescriptions = tableState
        }
        
        viewModel.onSaveButtonStateChange = { [weak self] isReadyForSaving in
            self?.renderSaveButton(isEnabled: isReadyForSaving)
        }
        
        viewModel.onCategorySelectionRequest = { [weak self] selectedCategory in
            self?.analyticsService.report(
                event: .click,
                screen: .trackerConfiguration,
                item: .category
            )
            
            self?.showCategorySelectionScreen(
                selectedCategory: selectedCategory
            )
        }
        
        viewModel.onScheduleSelectionRequest = { [weak self] schedule in
            self?.analyticsService.report(
                event: .click,
                screen: .trackerConfiguration,
                item: .schedule
            )
            
            self?.showScheduleSelectionScreen(
                schedule: schedule
            )
        }
        
        viewModel.onCloseScreen = { [weak self] in
            self?.closeScreen()
        }
    }
    
    // MARK: - Content State
    private func renderSaveButton(isEnabled: Bool) {
        if isEnabled {
            saveButton.setTitleColor(.ypWhite, for: .normal)
            saveButton.backgroundColor = .ypBlack
            saveButton.isUserInteractionEnabled = true
        } else {
            let saveButtonTitleColor = UIColor.ypWhite.resolvedColor(
                with: UITraitCollection(userInterfaceStyle: .light)
            )
            saveButton.setTitleColor(saveButtonTitleColor, for: .normal)
            saveButton.backgroundColor = .ypGray
            saveButton.isUserInteractionEnabled = false
        }
    }
}

// MARK: - TableViewControllerDelegateProtocol
extension TrackerConfigurationViewController: TableViewControllerDelegateProtocol {
    
    func didSelectRowAt(_ index: Int) {
        viewModel.didSelectRowAt(index)
    }

    func didTapEdit(at index: Int) { }
    func didTapDelete(at index: Int) { }
    func didChangeSwitcherValueAt(row: Int, newValue: Bool) { }
}

// MARK: - TextFieldViewControllerDelegateProtocol
extension TrackerConfigurationViewController: TextFieldViewControllerDelegateProtocol {
    
    func didChangeInputText(_ text: String) {
        viewModel.didChangeInputText(text)
    }

    func didFinishInputEditing(_ text: String) {
        viewModel.didChangeInputText(text)
    }
}

// MARK: - CategorySelectionViewControllerDelegateProtocol
extension TrackerConfigurationViewController: CategorySelectionViewControllerDelegateProtocol {
    
    func didSelectCategory(_ category: TrackerCategory) {
        viewModel.didSelectCategory(category)
    }
}

// MARK: - ScheduleSelectionViewControllerDelegateProtocol
extension TrackerConfigurationViewController: ScheduleSelectionViewControllerDelegateProtocol {
    
    func didSelectSchedule(_ schedule: Set<Weekday>) {
        viewModel.didSelectSchedule(schedule)
    }
}

// MARK: - TrackerAttributesCollectionViewControllerDelegateProtocol
extension TrackerConfigurationViewController: TrackerAttributesCollectionViewControllerDelegateProtocol {
    
    func didSelectEmoji(_ emoji: String) {
        analyticsService.report(event: .click, screen: .trackerConfiguration, item: .emoji)
        viewModel.didSelectEmoji(emoji)
    }

    func didSelectColor(_ color: UIColor) {
        analyticsService.report(event: .click, screen: .trackerConfiguration, item: .color)
        viewModel.didSelectColor(color)
    }
}
