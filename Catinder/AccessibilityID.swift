enum AccessibilityID {
    static let loading = "cat.loading"
    static let image = "cat.image"
    static let name = "cat.name"
    static let error = "cat.error"
    static let retry = "cat.retry"
    static let next = "cat.next"
    static let favorite = "cat.favorite"
    static let navDiscovery = "nav.discovery"
    static let navFavorites = "nav.favorites"
    static let favoritesEmpty = "favorites.empty"

    static func favorite(_ id: String) -> String { "favorites.row.\(id)" }
    static func favoriteRemove(_ id: String) -> String { "favorites.remove.\(id)" }
}
