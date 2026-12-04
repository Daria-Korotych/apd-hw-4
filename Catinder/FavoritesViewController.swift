import UIKit

final class FavoritesViewController: UIViewController {
    private enum Text {
        static let title = "Favorites"
        static let empty = "No favorites yet"
    }

    private let store: FavoritesStore
    private let emptyLabel = UILabel()

    init(store: FavoritesStore) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
        title = Text.title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        emptyLabel.text = Text.empty
        emptyLabel.font = .preferredFont(forTextStyle: .title2)
        emptyLabel.adjustsFontForContentSizeCategory = true
        emptyLabel.textAlignment = .center
        emptyLabel.accessibilityIdentifier = AccessibilityID.favoritesEmpty
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            emptyLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        emptyLabel.isHidden = !store.cats.isEmpty
    }
}
