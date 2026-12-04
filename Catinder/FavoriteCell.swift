import UIKit

final class FavoriteCell: UITableViewCell {
    static let reuseID = "FavoriteCell"

    private enum Text {
        static let remove = "Remove"
    }

    private enum Layout {
        static let spacing: CGFloat = 12
        static let imageSide: CGFloat = 44
    }

    var onRemove: (() -> Void)?

    private let photoView = UIImageView()
    private let nameLabel = UILabel()
    private let breedLabel = UILabel()
    private let removeButton = UIButton(configuration: .borderless())

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none

        photoView.contentMode = .scaleAspectFit
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.adjustsFontForContentSizeCategory = true
        breedLabel.font = .preferredFont(forTextStyle: .subheadline)
        breedLabel.adjustsFontForContentSizeCategory = true
        breedLabel.textColor = .secondaryLabel
        removeButton.configuration?.title = Text.remove
        removeButton.addAction(UIAction { [weak self] _ in self?.onRemove?() }, for: .primaryActionTriggered)

        let labels = UIStackView(arrangedSubviews: [nameLabel, breedLabel])
        labels.axis = .vertical
        let row = UIStackView(arrangedSubviews: [photoView, labels, removeButton])
        row.alignment = .center
        row.spacing = Layout.spacing
        row.translatesAutoresizingMaskIntoConstraints = false
        removeButton.setContentHuggingPriority(.required, for: .horizontal)
        contentView.addSubview(row)

        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            photoView.widthAnchor.constraint(equalToConstant: Layout.imageSide),
            photoView.heightAnchor.constraint(equalToConstant: Layout.imageSide),
            row.topAnchor.constraint(equalTo: margins.topAnchor),
            row.bottomAnchor.constraint(equalTo: margins.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: margins.trailingAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func configure(with cat: Cat) {
        // Identifier and value on the cell itself (not an accessibility element), so XCUITest sees one
        // `favorite.<id>` cell whose Remove button stays a separately reachable child.
        accessibilityIdentifier = AccessibilityID.favorite(cat.id)
        accessibilityValue = cat.id
        removeButton.accessibilityIdentifier = AccessibilityID.favoriteRemove(cat.id)
        photoView.image = UIImage(systemName: cat.imageName)
        nameLabel.text = cat.id.capitalized
        breedLabel.text = cat.breedName
    }
}
