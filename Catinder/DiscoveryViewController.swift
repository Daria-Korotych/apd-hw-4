import UIKit

final class DiscoveryViewController: UIViewController {
    private enum Text {
        static let title = "Discover"
        static let error = "Couldn't load a cat."
        static let retry = "Try again"
        static let next = "Next"
        static let favorite = "Favorite"
        static let saved = "Saved"
        static let nameSeparator = " · "
        static let photoPrefix = "Photo of "
    }

    private enum Layout {
        static let spacing: CGFloat = 16
        static let imageSide: CGFloat = 200
        static let horizontalInset: CGFloat = 24
    }

    private let viewModel: DiscoveryViewModel

    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let errorLabel = UILabel()
    private let retryButton = UIButton(configuration: .filled())
    private let nextButton = UIButton(configuration: .filled())
    private let favoriteButton = UIButton(configuration: .tinted())

    init(viewModel: DiscoveryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = Text.title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureViews()
        viewModel.onChange = { [weak self] in self?.render() }
        viewModel.requestNext()
        render()
    }

    /// Re-render only: the favorites tab may have removed the displayed cat. Never starts a request.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        render()
    }

    private func configureViews() {
        loadingIndicator.accessibilityIdentifier = AccessibilityID.loading

        imageView.contentMode = .scaleAspectFit
        imageView.isAccessibilityElement = true
        imageView.accessibilityIdentifier = AccessibilityID.image

        nameLabel.font = .preferredFont(forTextStyle: .title1)
        nameLabel.adjustsFontForContentSizeCategory = true
        nameLabel.textAlignment = .center
        nameLabel.accessibilityIdentifier = AccessibilityID.name

        errorLabel.font = .preferredFont(forTextStyle: .body)
        errorLabel.adjustsFontForContentSizeCategory = true
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.text = Text.error
        errorLabel.accessibilityIdentifier = AccessibilityID.error

        configure(retryButton, title: Text.retry, identifier: AccessibilityID.retry) { [weak self] in
            self?.viewModel.requestNext()
        }
        configure(nextButton, title: Text.next, identifier: AccessibilityID.next) { [weak self] in
            self?.viewModel.requestNext()
        }
        configure(favoriteButton, title: Text.favorite, identifier: AccessibilityID.favorite) { [weak self] in
            self?.viewModel.favoriteCurrent()
        }

        let stack = UIStackView(arrangedSubviews: [
            loadingIndicator, imageView, nameLabel, errorLabel, retryButton, nextButton, favoriteButton
        ])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = Layout.spacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: Layout.imageSide),
            imageView.heightAnchor.constraint(equalToConstant: Layout.imageSide),
            stack.centerYAnchor.constraint(equalTo: guide.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: Layout.horizontalInset),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -Layout.horizontalInset)
        ])
    }

    private func configure(_ button: UIButton, title: String, identifier: String, action: @escaping () -> Void) {
        button.configuration?.title = title
        button.accessibilityIdentifier = identifier
        button.addAction(UIAction { _ in action() }, for: .primaryActionTriggered)
    }

    private func render() {
        let state = viewModel.state
        let cat: Cat? = if case .loaded(let cat) = state { cat } else { nil }
        let isLoading = state == .loading
        let isFailed = state == .failed

        if isLoading { loadingIndicator.startAnimating() } else { loadingIndicator.stopAnimating() }
        loadingIndicator.isHidden = !isLoading

        imageView.image = cat.flatMap { UIImage(systemName: $0.imageName) }
        imageView.accessibilityLabel = cat.map { Text.photoPrefix + displayName($0) }
        nameLabel.text = cat.map { displayName($0) + Text.nameSeparator + $0.breedName }
        nameLabel.accessibilityValue = cat?.id
        favoriteButton.configuration?.title = viewModel.isCurrentFavorite ? Text.saved : Text.favorite

        // Unavailable controls are hidden as well as disabled: XCUITest reports a visible disabled button as hittable.
        imageView.isHidden = cat == nil
        nameLabel.isHidden = cat == nil
        setAvailable(nextButton, cat != nil)
        setAvailable(favoriteButton, cat != nil)
        errorLabel.isHidden = !isFailed
        setAvailable(retryButton, isFailed)
    }

    private func setAvailable(_ button: UIButton, _ isAvailable: Bool) {
        button.isEnabled = isAvailable
        button.isHidden = !isAvailable
    }

    private func displayName(_ cat: Cat) -> String {
        cat.id.capitalized
    }
}
