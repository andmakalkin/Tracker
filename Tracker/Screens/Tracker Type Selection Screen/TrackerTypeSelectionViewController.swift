import UIKit
import RswiftResources

final class TrackerTypeSelectionViewController: UIViewController {
    
    // MARK: - Dependencies
    private let screenFactory: TrackerTypeSelectionScreenFactoryProtocol
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - UI Elements
    private lazy var titleLabel = UILabel()
    
    private lazy var containerView = UIView()
    private lazy var stackView = UIStackView()
    
    private lazy var newRegularTrackerButton = UIButton(type: .custom)
    private lazy var newIrregularTrackerButton = UIButton(type: .custom)
    
    // MARK: - Initialization
    init(
        screenFactory: TrackerTypeSelectionScreenFactoryProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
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
        
        setupView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        analyticsService.report(event: .open, screen: .trackerTypeSelection)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .trackerTypeSelection)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .ypWhite
        
        setupTitleLabel()
        setupContainerView()
        setupStackView()
        setupNewRegularTrackerButton()
        setupNewIrregularTrackerButton()
    }
    
    private func setupTitleLabel() {
        titleLabel.text = R.string.localizable.trackerTypeSelectionTitle()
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
    
    private func setupContainerView() {
        view.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 14
            ),
            containerView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            containerView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),
            containerView.bottomAnchor.constraint(
                equalTo: view.bottomAnchor
            ),
        ])
    }
    
    private func setupStackView() {
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = 16
        
        containerView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(
                equalTo: containerView.centerYAnchor
            ),
            stackView.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor
            ),
            stackView.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor
            ),
        ])
    }
    
    private func setupNewRegularTrackerButton() {
        setupButton(
            newRegularTrackerButton,
            withText: R.string.localizable.trackerTypeSelectionButtonRegular()
        )
        
        newRegularTrackerButton.addTarget(
            self,
            action: #selector(newRegularTrackerButtonDidTap),
            for: .touchUpInside
        )
        
        stackView.addArrangedSubview(newRegularTrackerButton)
        newRegularTrackerButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            newRegularTrackerButton.heightAnchor.constraint(
                equalToConstant: 60
            ),
        ])
    }

    private func setupNewIrregularTrackerButton() {
        setupButton(
            newIrregularTrackerButton,
            withText: R.string.localizable.trackerTypeSelectionButtonIrregular()
        )
        
        newIrregularTrackerButton.addTarget(
            self,
            action: #selector(newIrregularTrackerButtonDidTap),
            for: .touchUpInside
        )
        
        stackView.addArrangedSubview(newIrregularTrackerButton)
        newIrregularTrackerButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            newIrregularTrackerButton.heightAnchor.constraint(
                equalTo: newRegularTrackerButton.heightAnchor
            ),
        ])
    }

    private func setupButton(_ button: UIButton, withText text: String) {
        button.setTitle(text, for: .normal)
        button.setTitleColor(.ypWhite, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .ypBlack
        button.layer.cornerRadius = 16
        button.layer.masksToBounds = true
    }
    
    // MARK: - Actions
    @objc private func newRegularTrackerButtonDidTap() {
        analyticsService.report(event: .click, screen: .trackerTypeSelection, item: .regular)
        showTrackerConfigurationScreen(with: .regular)
    }
    
    @objc private func newIrregularTrackerButtonDidTap() {
        analyticsService.report(event: .click, screen: .trackerTypeSelection, item: .irregular)
        showTrackerConfigurationScreen(with: .irregular)
    }
    
    // MARK: - Navigation
    private func showTrackerConfigurationScreen(with trackerType: TrackerType) {
        let viewController = screenFactory.makeTrackerConfigurationScreen(
            trackerType: trackerType
        )
        
        navigationController?.pushViewController(
            viewController,
            animated: true
        )
    }
}
