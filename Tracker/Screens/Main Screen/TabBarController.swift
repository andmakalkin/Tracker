import UIKit
import RswiftResources

final class TabBarController: UITabBarController {
    
    // MARK: - Child View Controllers
    private let trackersViewController: UIViewController
    private let statisticsViewController: UIViewController
    
    // MARK: - Initialization
    init(
        trackersViewController: UIViewController,
        statisticsViewController: UIViewController
    ) {
        self.trackersViewController = trackersViewController
        self.statisticsViewController = statisticsViewController
        
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupTabBar()
        setupTabBarItems()
        
        viewControllers = [trackersViewController, statisticsViewController]
    }
    
    // MARK: - UI Setup
    private func setupTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = UIColor(white: 0, alpha: 0.3)
        
        let itemAppearance = appearance.stackedLayoutAppearance
        itemAppearance.selected.iconColor = .ypBlue
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.ypBlue]
        itemAppearance.normal.iconColor = .ypGray
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.ypGray]
        
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        
        tabBar.isTranslucent = true
        tabBar.tintColor = .clear
        tabBar.backgroundColor = .clear
    }
    
    private func setupTabBarItems() {
        trackersViewController.tabBarItem = UITabBarItem(
            title: R.string.localizable.tabTrackers(),
            image: UIImage(resource: .tabBarTrackersActive),
            selectedImage: nil
        )
        
        statisticsViewController.tabBarItem = UITabBarItem(
            title: R.string.localizable.tabStatistics(),
            image: UIImage(resource: .tabBarStatisticsActive),
            selectedImage: nil
        )
    }
}
