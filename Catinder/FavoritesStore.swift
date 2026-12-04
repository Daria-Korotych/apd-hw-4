import Foundation

/// Favorites persisted as JSON. Every mutation is written synchronously and atomically before returning,
/// so the data survives the app being killed right after a change.
@MainActor
final class FavoritesStore {
    private static let fileName = "favorites.json"

    private let fileURL: URL
    private(set) var cats: [Cat]

    init(fileURL: URL) {
        self.fileURL = fileURL
        cats = (try? Data(contentsOf: fileURL)).flatMap { try? JSONDecoder().decode([Cat].self, from: $0) } ?? []
    }

    static func defaultFileURL() throws -> URL {
        try FileManager.default
            .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent(fileName)
    }

    func contains(id: String) -> Bool {
        cats.contains { $0.id == id }
    }

    func add(_ cat: Cat) {
        guard !contains(id: cat.id) else { return }
        cats.append(cat)
        save()
    }

    func remove(id: String) {
        guard contains(id: id) else { return }
        cats.removeAll { $0.id == id }
        save()
    }

    func removeAll() {
        guard !cats.isEmpty else { return }
        cats.removeAll()
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(cats) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
