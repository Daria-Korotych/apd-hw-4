import XCTest
@testable import Catinder

@MainActor
private final class StubCatService: CatService {
    var results: [Result<Cat, Error>]
    private(set) var callCount = 0

    init(results: [Result<Cat, Error>]) { self.results = results }

    func nextCat(breedID: String?) async throws -> Cat {
        callCount += 1
        await Task.yield()
        return try results.removeFirst().get()
    }
}

@MainActor
final class DiscoveryViewModelTests: XCTestCase {
    private static let fileExtension = "json"
    private static let minimumChangeCount = 2

    private var fileURL: URL!
    private var favorites: FavoritesStore!
    private var milo: Cat { FixtureCatService.cats[0] }

    override func setUp() {
        super.setUp()
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(Self.fileExtension)
        favorites = FavoritesStore(fileURL: fileURL)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL)
        super.tearDown()
    }

    private func makeViewModel(_ service: StubCatService) -> DiscoveryViewModel {
        DiscoveryViewModel(service: service, favorites: favorites)
    }

    func testSuccessLoadsCat() async {
        let viewModel = makeViewModel(StubCatService(results: [.success(milo)]))
        await viewModel.requestNext()?.value
        XCTAssertEqual(viewModel.state, .loaded(milo))
    }

    func testFailureThenRetry() async {
        let service = StubCatService(results: [.failure(FixtureFailure.unavailable), .success(milo)])
        let viewModel = makeViewModel(service)
        await viewModel.requestNext()?.value
        XCTAssertEqual(viewModel.state, .failed)
        await viewModel.requestNext()?.value
        XCTAssertEqual(viewModel.state, .loaded(milo))
        XCTAssertEqual(service.callCount, 2)
    }

    func testRequestWhileLoadingIsIgnored() async {
        let service = StubCatService(results: [.success(milo)])
        let viewModel = makeViewModel(service)
        let first = viewModel.requestNext()
        XCTAssertNotNil(first)
        XCTAssertNil(viewModel.requestNext())
        await first?.value
        XCTAssertEqual(service.callCount, 1)
    }

    func testFavoriteCurrentOnlyWhenLoaded() async {
        let viewModel = makeViewModel(StubCatService(results: [.success(milo)]))
        let task = viewModel.requestNext()
        viewModel.favoriteCurrent()
        XCTAssertTrue(favorites.cats.isEmpty)
        XCTAssertFalse(viewModel.isCurrentFavorite)
        await task?.value
        viewModel.favoriteCurrent()
        viewModel.favoriteCurrent()
        XCTAssertEqual(favorites.cats.map(\.id), [milo.id])
        XCTAssertTrue(viewModel.isCurrentFavorite)
    }

    func testOnChangeFiresForLoadingAndResult() async {
        let viewModel = makeViewModel(StubCatService(results: [.success(milo)]))
        var changeCount = 0
        viewModel.onChange = { changeCount += 1 }
        await viewModel.requestNext()?.value
        XCTAssertGreaterThanOrEqual(changeCount, Self.minimumChangeCount)
    }
}
