import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        
        let window = UIWindow(windowScene: windowScene)
        let screenFactory = AppScreenFactory()
        let initialViewController: UIViewController
        
        if UserDefaults.standard.bool(forKey: UserDefaultsKey.didShowOnboarding) {
            initialViewController = screenFactory.makeTabBarController()
        } else {
            initialViewController = screenFactory.makeOnboardingViewController()
        }
        
        window.rootViewController = initialViewController
        window.makeKeyAndVisible()
        
        self.window = window
    }
}
