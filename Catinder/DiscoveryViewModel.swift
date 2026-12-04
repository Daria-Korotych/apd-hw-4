import Foundation

@MainActor
final class DiscoveryViewModel {
    enum State: Equatable {
        case loading
        case loaded(Cat)
        case failed
    }

    private let service: CatService
    private let favorites: FavoritesStore
    private var isRequesting = false

    private(set) var state: State = .loading
    var onChange: (() -> Void)?

    init(service: CatService, favorites: FavoritesStore) {
        self.service = service
        self.favorites = favorites
    }

    var isCurrentFavorite: Bool {
        guard case .loaded(let cat) = state else { return false }
        return favorites.contains(id: cat.id)
    }

    @discardableResult
    func requestNext() -> Task<Void, Never>? {
        guard !isRequesting else { return nil }
        isRequesting = true
        state = .loading
        onChange?()
        return Task {
            do {
                state = .loaded(try await service.nextCat(breedID: nil))
            } catch {
                state = .failed
            }
            isRequesting = false
            onChange?()
        }
    }

    func favoriteCurrent() {
        guard case .loaded(let cat) = state else { return }
        favorites.add(cat)
        onChange?()
    }
}
