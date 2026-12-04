import XCTest
@testable import Catinder

@MainActor
final class FavoritesStoreTests: XCTestCase {
    private static let fileExtension = "json"
    private static let corruptContents = "not json"

    private var fileURL: URL!
    private var milo: Cat { FixtureCatService.cats[0] }
    private var luna: Cat { FixtureCatService.cats[1] }

    override func setUp() {
        super.setUp()
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(Self.fileExtension)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL)
        super.tearDown()
    }

    func testAddKeepsInsertionOrder() async {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(milo)
        store.add(luna)
        XCTAssertEqual(store.cats.map(\.id), [milo.id, luna.id])
    }

    func testAddingTwiceIsIdempotent() async {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(milo)
        store.add(milo)
        XCTAssertEqual(store.cats.map(\.id), [milo.id])
    }

    func testRemoveThenReaddAppends() async {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(milo)
        store.add(luna)
        store.remove(id: milo.id)
        store.add(milo)
        XCTAssertEqual(store.cats.map(\.id), [luna.id, milo.id])
    }

    func testPersistsAcrossInstances() async {
        let first = FavoritesStore(fileURL: fileURL)
        first.add(milo)
        first.add(luna)
        first.remove(id: luna.id)
        let second = FavoritesStore(fileURL: fileURL)
        XCTAssertEqual(second.cats, [milo])
        XCTAssertTrue(second.contains(id: milo.id))
        XCTAssertFalse(second.contains(id: luna.id))
    }

    func testRemoveAllPersists() async {
        let first = FavoritesStore(fileURL: fileURL)
        first.add(milo)
        first.removeAll()
        XCTAssertTrue(FavoritesStore(fileURL: fileURL).cats.isEmpty)
    }

    func testMissingFileLoadsEmpty() async {
        XCTAssertTrue(FavoritesStore(fileURL: fileURL).cats.isEmpty)
    }

    func testCorruptFileLoadsEmpty() async throws {
        try Data(Self.corruptContents.utf8).write(to: fileURL)
        XCTAssertTrue(FavoritesStore(fileURL: fileURL).cats.isEmpty)
    }
}
