import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    private enum Tab {
        static let discoveryTitle = "Discover"
        static let discoveryImage = "cat"
        static let favoritesTitle = "Favorites"
        static let favoritesImage = "heart"
        static let initialIndex = 0
    }

    private static let fallbackFileName = "favorites.json"

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let configuration = AppConfiguration(environment: ProcessInfo.processInfo.environment)
        let fileURL = (try? FavoritesStore.defaultFileURL())
            ?? FileManager.default.temporaryDirectory.appendingPathComponent(Self.fallbackFileName)
        let store = FavoritesStore(fileURL: fileURL)
        if configuration.shouldReset {
            store.removeAll()
        }

        let viewModel = DiscoveryViewModel(service: configuration.makeService(), favorites: store)
        let discovery = UINavigationController(rootViewController: DiscoveryViewController(viewModel: viewModel))
        discovery.tabBarItem = makeItem(Tab.discoveryTitle, Tab.discoveryImage, AccessibilityID.navDiscovery)
        let favorites = UINavigationController(rootViewController: FavoritesViewController(store: store))
        favorites.tabBarItem = makeItem(Tab.favoritesTitle, Tab.favoritesImage, AccessibilityID.navFavorites)

        let tabs = UITabBarController()
        tabs.viewControllers = [discovery, favorites]
        tabs.selectedIndex = Tab.initialIndex

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        self.window = window
    }

    private func makeItem(_ title: String, _ systemImage: String, _ identifier: String) -> UITabBarItem {
        let item = UITabBarItem(title: title, image: UIImage(systemName: systemImage), selectedImage: nil)
        item.accessibilityIdentifier = identifier
        return item
    }
}
