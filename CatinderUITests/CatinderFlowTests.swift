import XCTest

final class CatinderFlowTests: XCTestCase {
    private typealias Kit = CatinderTestKit
    private typealias ID = CatinderTestKit.ID
    private typealias CatID = CatinderTestKit.CatID

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testLoadingHidesActions() {
        let app = Kit.launch(.loading, reset: true)

        XCTAssertTrue(Kit.element(ID.loading, in: app).waitForExistence(timeout: Kit.timeout))
        XCTAssertFalse(app.buttons[ID.next].isHittable)
        XCTAssertFalse(app.buttons[ID.favorite].isHittable)
        XCTAssertFalse(Kit.element(ID.image, in: app).exists)
        XCTAssertFalse(Kit.element(ID.name, in: app).exists)
        XCTAssertFalse(Kit.element(ID.retry, in: app).exists)

        let favoritesTab = app.buttons[ID.navFavorites]
        XCTAssertTrue(favoritesTab.isHittable)
        favoritesTab.tap()
        XCTAssertTrue(Kit.element(ID.favoritesEmpty, in: app).waitForExistence(timeout: Kit.timeout))
    }

    func testFirstCatThenNextCycles() {
        let app = Kit.launch(.success, reset: true)

        XCTAssertTrue(Kit.element(ID.image, in: app).waitForExistence(timeout: Kit.timeout))
        let name = Kit.element(ID.name, in: app)
        Kit.waitForValue(name, CatID.milo)

        for expected in [CatID.luna, CatID.leo, CatID.milo] {
            app.buttons[ID.next].tap()
            Kit.waitForValue(name, expected)
        }
    }

    func testFailFirstThenRetry() {
        let app = Kit.launch(.failFirst, reset: true)

        XCTAssertTrue(Kit.element(ID.error, in: app).waitForExistence(timeout: Kit.timeout))
        let retry = app.buttons[ID.retry]
        XCTAssertTrue(retry.exists)
        XCTAssertFalse(app.buttons[ID.next].isHittable)
        XCTAssertFalse(app.buttons[ID.favorite].isHittable)

        retry.tap()
        Kit.waitForValue(Kit.element(ID.name, in: app), CatID.milo)
    }

    func testDiscoveryInitiallySelected() {
        let app = Kit.launch(.success, reset: true)

        let discoveryTab = app.buttons[ID.navDiscovery]
        XCTAssertTrue(discoveryTab.waitForExistence(timeout: Kit.timeout))
        XCTAssertTrue(discoveryTab.isSelected)
        XCTAssertTrue(discoveryTab.isHittable)
        XCTAssertTrue(app.buttons[ID.navFavorites].isHittable)
    }

    func testFavoritesAddIdempotentOrderAndRemove() {
        let app = Kit.launch(.success, reset: true)

        app.buttons[ID.navFavorites].tap()
        XCTAssertTrue(Kit.element(ID.favoritesEmpty, in: app).waitForExistence(timeout: Kit.timeout))
        app.buttons[ID.navDiscovery].tap()

        let name = Kit.element(ID.name, in: app)
        Kit.waitForValue(name, CatID.milo)
        app.buttons[ID.favorite].tap()
        app.buttons[ID.favorite].tap()
        app.buttons[ID.next].tap()
        Kit.waitForValue(name, CatID.luna)
        app.buttons[ID.favorite].tap()

        app.buttons[ID.navFavorites].tap()
        let milo = app.cells[ID.favorite(CatID.milo)]
        let luna = app.cells[ID.favorite(CatID.luna)]
        XCTAssertTrue(milo.waitForExistence(timeout: Kit.timeout))
        XCTAssertTrue(luna.exists)
        XCTAssertEqual(milo.value as? String, CatID.milo)
        XCTAssertEqual(luna.value as? String, CatID.luna)
        XCTAssertTrue(milo.isHittable)
        XCTAssertEqual(app.cells.count, Self.twoFavorites)
        XCTAssertLessThan(milo.frame.minY, luna.frame.minY)

        app.buttons[ID.favoriteRemove(CatID.milo)].tap()
        XCTAssertTrue(milo.waitForNonExistence(timeout: Kit.timeout))
        XCTAssertTrue(luna.exists)

        app.buttons[ID.favoriteRemove(CatID.luna)].tap()
        XCTAssertTrue(luna.waitForNonExistence(timeout: Kit.timeout))
        XCTAssertTrue(Kit.element(ID.favoritesEmpty, in: app).waitForExistence(timeout: Kit.timeout))

        app.buttons[ID.navDiscovery].tap()
        Kit.waitForValue(name, CatID.luna)
        XCTAssertFalse(Kit.element(ID.loading, in: app).exists)
    }

    func testRemoveThenResaveAppends() {
        let app = Kit.launch(.success, reset: true)
        let name = Kit.element(ID.name, in: app)
        let favorite = app.buttons[ID.favorite]

        Kit.waitForValue(name, CatID.milo)
        favorite.tap()
        app.buttons[ID.next].tap()
        Kit.waitForValue(name, CatID.luna)
        favorite.tap()

        app.buttons[ID.navFavorites].tap()
        let remove = app.buttons[ID.favoriteRemove(CatID.milo)]
        XCTAssertTrue(remove.waitForExistence(timeout: Kit.timeout))
        remove.tap()
        app.buttons[ID.navDiscovery].tap()

        for expected in [CatID.leo, CatID.milo] {
            app.buttons[ID.next].tap()
            Kit.waitForValue(name, expected)
        }
        XCTAssertEqual(favorite.label, Self.favoriteTitle)
        favorite.tap()
        XCTAssertEqual(favorite.label, Self.savedTitle)

        app.buttons[ID.navFavorites].tap()
        let luna = app.cells[ID.favorite(CatID.luna)]
        let milo = app.cells[ID.favorite(CatID.milo)]
        XCTAssertTrue(milo.waitForExistence(timeout: Kit.timeout))
        XCTAssertEqual(app.cells.count, Self.twoFavorites)
        XCTAssertLessThan(luna.frame.minY, milo.frame.minY)
    }

    func testTabSwitchDuringLoadingStartsNoRequest() {
        let app = Kit.launch(.loading, reset: true)
        XCTAssertTrue(Kit.element(ID.loading, in: app).waitForExistence(timeout: Kit.timeout))

        app.buttons[ID.navFavorites].tap()
        app.buttons[ID.navDiscovery].tap()

        XCTAssertTrue(Kit.element(ID.loading, in: app).exists)
        XCTAssertFalse(Kit.element(ID.name, in: app).exists)
    }

    func testFavoritesSurviveRelaunch() {
        var app = Kit.launch(.success, reset: true)
        let name = Kit.element(ID.name, in: app)

        Kit.waitForValue(name, CatID.milo)
        app.buttons[ID.favorite].tap()
        app.buttons[ID.next].tap()
        Kit.waitForValue(name, CatID.luna)
        app.buttons[ID.favorite].tap()
        app.terminate()

        app = Kit.launch(.success, reset: false)
        app.buttons[ID.navFavorites].tap()
        XCTAssertTrue(app.cells[ID.favorite(CatID.milo)].waitForExistence(timeout: Kit.timeout))
        XCTAssertTrue(app.cells[ID.favorite(CatID.luna)].exists)
        app.buttons[ID.favoriteRemove(CatID.luna)].tap()
        app.terminate()

        app = Kit.launch(.success, reset: false)
        app.buttons[ID.navFavorites].tap()
        XCTAssertTrue(app.cells[ID.favorite(CatID.milo)].waitForExistence(timeout: Kit.timeout))
        XCTAssertFalse(app.cells[ID.favorite(CatID.luna)].exists)
    }

    private static let twoFavorites = 2
    private static let favoriteTitle = "Favorite"
    private static let savedTitle = "Saved"
}
