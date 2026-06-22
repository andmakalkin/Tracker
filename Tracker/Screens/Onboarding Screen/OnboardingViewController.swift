import UIKit
import RswiftResources

final class OnboardingViewController: UIPageViewController {
    
    // MARK: - Dependencies
    private let screenFactory: OnboardingScreenFactoryProtocol
    private let analyticsService: AnalyticsServiceProtocol
    
    // MARK: - Child View Controllers
    private let firstViewController = UIViewController()
    private let secondViewController = UIViewController()
    
    // MARK: - UI Elements
    private lazy var pageControl = UIPageControl()
    private lazy var doneButton = UIButton(type: .custom)
    
    // MARK: - Data
    private lazy var pages: [UIViewController] = [
        firstViewController,
        secondViewController
    ]
    
    // MARK: - Initialization
    init(
        screenFactory: OnboardingScreenFactoryProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        self.screenFactory = screenFactory
        self.analyticsService = analyticsService
        
        super.init(
            transitionStyle: .scroll,
            navigationOrientation: .horizontal
        )
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        dataSource = self
        delegate = self
        
        setupView()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        analyticsService.report(event: .open, screen: .onboarding)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        analyticsService.report(event: .close, screen: .onboarding)
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.overrideUserInterfaceStyle = .light
        view.backgroundColor = .ypWhite
        
        setupDoneButton()
        setupFirstViewController()
        setupSecondViewController()
        setupPageControl()
        setupPageViewController()
    }
    
    private func setupDoneButton() {
        doneButton.addTarget(
            self,
            action: #selector(doneButtonDidTap),
            for: .touchUpInside
        )
        
        doneButton.setTitle(R.string.localizable.onboardingButtonFinish(), for: .normal)
        doneButton.setTitleColor(.ypWhite, for: .normal)
        doneButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        doneButton.backgroundColor = .ypBlack
        doneButton.layer.cornerRadius = 16
        doneButton.layer.masksToBounds = true
        
        view.addSubview(doneButton)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            doneButton.leadingAnchor.constraint(
                equalTo: view.leadingAnchor,
                constant: 20
            ),
            doneButton.trailingAnchor.constraint(
                equalTo: view.trailingAnchor,
                constant: -20
            ),
            doneButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -50
            ),
            doneButton.heightAnchor.constraint(
                equalToConstant: 60
            ),
        ])
    }
    
    private func setupFirstViewController() {
        setupViewController(
            firstViewController,
            backgroundImage: UIImage(resource: .onboardingBackgroundBlue),
            text: R.string.localizable.onboardingPage1Label()
        )
    }
    
    private func setupSecondViewController() {
        setupViewController(
            secondViewController,
            backgroundImage: UIImage(resource: .onboardingBackgroundRed),
            text: R.string.localizable.onboardingPage2Label()
        )
    }
    
    private func setupPageControl() {
        pageControl.addTarget(
            self,
            action: #selector(pageControlValueDidChange),
            for: .valueChanged
        )
        
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .ypBlack
        pageControl.pageIndicatorTintColor = .ypBlack.withAlphaComponent(0.3)
        
        view.addSubview(pageControl)
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(
                equalTo: doneButton.topAnchor,
                constant: -24
            ),
            pageControl.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
        ])
    }
    
    private func setupPageViewController() {
        if let first = pages.first {
            setViewControllers(
                [first],
                direction: .forward,
                animated: true,
                completion: nil
            )
        }
    }
    
    private func setupViewController(
        _ viewController: UIViewController,
        backgroundImage: UIImage,
        text: String
    ) {
        let backgroundImageView = UIImageView()
        backgroundImageView.image = backgroundImage
        backgroundImageView.contentMode = .scaleAspectFill
        
        let textLabel = UILabel()
        textLabel.text = text
        textLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        textLabel.numberOfLines = 2
        textLabel.textAlignment = .center
        textLabel.adjustsFontSizeToFitWidth = true
        textLabel.minimumScaleFactor = 0.5
        
        viewController.view.addSubview(backgroundImageView)
        viewController.view.addSubview(textLabel)
        
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(
                equalTo: viewController.view.topAnchor
            ),
            backgroundImageView.bottomAnchor.constraint(
                equalTo: viewController.view.bottomAnchor
            ),
            backgroundImageView.leadingAnchor.constraint(
                equalTo: viewController.view.leadingAnchor
            ),
            backgroundImageView.trailingAnchor.constraint(
                equalTo: viewController.view.trailingAnchor
            ),
            
            textLabel.leadingAnchor.constraint(
                equalTo: viewController.view.leadingAnchor,
                constant: 16
            ),
            textLabel.trailingAnchor.constraint(
                equalTo: viewController.view.trailingAnchor,
                constant: -16
            ),
            textLabel.bottomAnchor.constraint(
                equalTo: viewController.view.safeAreaLayoutGuide.bottomAnchor,
                constant: -270
            ),
        ])
    }
    
    // MARK: - Actions
    @objc private func doneButtonDidTap() {
        analyticsService.report(event: .click, screen: .onboarding, item: .done)
        
        UserDefaults.standard.set(
            true,
            forKey: UserDefaultsKey.didShowOnboarding
        )
        switchToMainScreen()
    }
    
    @objc private func pageControlValueDidChange(_ sender: UIPageControl) {
        guard
            let currentViewController = viewControllers?.first,
            let currentIndex = pages.firstIndex(of: currentViewController)
        else { return }
        
        let targetIndex = sender.currentPage
        
        guard targetIndex != currentIndex else { return }
        
        let direction: UIPageViewController.NavigationDirection = targetIndex > currentIndex
            ? .forward
            : .reverse
        
        setViewControllers(
            [pages[targetIndex]],
            direction: direction,
            animated: true
        ) { [weak self] completed in
            guard completed else { return }
            
            self?.analyticsService.report(event: .click, screen: .onboarding, item: .nextPage)
        }
    }
    
    // MARK: - Navigation
    private func switchToMainScreen() {
        guard
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let window = windowScene.windows.first
        else { return }
        
        let mainViewController = screenFactory.makeMainScreen()
        window.rootViewController = mainViewController
    }
}

// MARK: - UIPageViewControllerDataSource
extension OnboardingViewController: UIPageViewControllerDataSource {
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else {
            return nil
        }
        
        let previousIndex = viewControllerIndex - 1
        
        guard previousIndex >= 0 else {
            return pages.last
        }
        
        return pages[previousIndex]
    }
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else {
            return nil
        }
        
        let nextIndex = viewControllerIndex + 1
        
        guard nextIndex < pages.count else {
            return pages.first
        }
        
        return pages[nextIndex]
    }
}

// MARK: - UIPageViewControllerDelegate
extension OnboardingViewController: UIPageViewControllerDelegate {
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard completed,
              let currentViewController = pageViewController.viewControllers?.first,
              let currentIndex = pages.firstIndex(of: currentViewController)
        else { return }
        
        pageControl.currentPage = currentIndex
        analyticsService.report(event: .click, screen: .onboarding, item: .nextPage)
    }
}
