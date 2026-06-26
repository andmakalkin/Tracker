import UIKit
import RswiftResources

final class StatisticsViewController: UIViewController {
    
    // MARK: - Dependencies
    private let viewModel: StatisticsViewModel
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - UI Elements
    private lazy var titleLabel = UILabel()

    private lazy var scrollView = UIScrollView()
    private lazy var contentStackView = UIStackView()
    
    private lazy var cardViews: [StatisticsCardView] = (0..<4).map { _ in
        StatisticsCardView()
    }

    private lazy var stubContainerView = UIView()
    private lazy var stubStackView = UIStackView()
    private lazy var stubImageView = UIImageView()
    private lazy var stubTextLabel = UILabel()
    
    // MARK: - Initialization
    init(
        viewModel: StatisticsViewModel,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.viewModel = viewModel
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
        bind()
        viewModel.loadData()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        analyticsService.report(event: .open, screen: .statistics)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .statistics)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .ypWhite
        
        setupTitleLabel()
        setupStub()
        setupScrollView()
        setupContentStackView()
        
        cardViews.forEach {
            contentStackView.addArrangedSubview($0)
        }
    }
    
    private func setupTitleLabel() {
        titleLabel.text = R.string.localizable.statisticsTitle()
        titleLabel.textColor = .ypBlack
        titleLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        
        view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor,
                constant: 44
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 16
            ),
        ])
    }
    
    private func setupStub() {
        stubTextLabel.text = R.string.localizable.statisticsStubLabel()
        stubTextLabel.textColor = .ypBlack
        stubTextLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        
        stubImageView.image = UIImage(resource: .stubStatistics)
        
        stubStackView.axis = .vertical
        stubStackView.alignment = .center
        stubStackView.distribution = .fill
        stubStackView.spacing = 8
        
        view.addSubview(stubContainerView)
        stubContainerView.addSubview(stubStackView)
        stubStackView.addArrangedSubview(stubImageView)
        stubStackView.addArrangedSubview(stubTextLabel)
        
        stubContainerView.translatesAutoresizingMaskIntoConstraints = false
        stubStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stubContainerView.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor
            ),
            stubContainerView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),
            stubContainerView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            stubContainerView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            stubStackView.centerXAnchor.constraint(
                equalTo: stubContainerView.centerXAnchor
            ),
            stubStackView.centerYAnchor.constraint(
                equalTo: stubContainerView.centerYAnchor
            ),
            stubImageView.widthAnchor.constraint(
                equalToConstant: 80
            ),
            stubImageView.heightAnchor.constraint(
                equalToConstant: 80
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
                constant: 53
            ),
            scrollView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor
            ),
        ])
    }
    
    private func setupContentStackView() {
        contentStackView.axis = .vertical
        contentStackView.spacing = 12
        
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
    
    // MARK: - Binding
    private func bind() {
        viewModel.onStatisticsStateChange = { [weak self] cards in
            guard
                let self,
                cards.count == cardViews.count else {
                return
            }
            
            zip(cards, self.cardViews).forEach { card, cardView in
                cardView.configure(with: card)
            }
        }
        
        viewModel.onEmptyStateChange = { [weak self] isEmpty in
            guard let self else { return }
            
            self.stubContainerView.isHidden = !isEmpty
            self.scrollView.isHidden = isEmpty
        }
    }
}
