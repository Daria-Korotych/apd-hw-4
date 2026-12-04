import UIKit

final class FavoritesViewController: UIViewController, UITableViewDataSource {
    private enum Text {
        static let title = "Favorites"
        static let empty = "No favorites yet"
    }

    private let store: FavoritesStore
    private let emptyLabel = UILabel()
    private let tableView = UITableView(frame: .zero, style: .plain)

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
        tableView.dataSource = self
        tableView.register(FavoriteCell.self, forCellReuseIdentifier: FavoriteCell.reuseID)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        view.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    private func reload() {
        tableView.reloadData()
        tableView.isHidden = store.cats.isEmpty
        emptyLabel.isHidden = !store.cats.isEmpty
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        store.cats.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: FavoriteCell.reuseID, for: indexPath) as! FavoriteCell
        let cat = store.cats[indexPath.row]
        cell.configure(with: cat)
        cell.onRemove = { [weak self] in
            self?.store.remove(id: cat.id)
            self?.reload()
        }
        return cell
    }
}
