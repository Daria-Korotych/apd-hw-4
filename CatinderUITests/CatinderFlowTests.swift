import XCTest

final class CatinderFlowTests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testLoadingHidesActions() {
        let app = XCUIApplication.launch(.loading, reset: true)

        XCTAssertTrue(app.element(UIID.loading).waitForExistence(timeout: uiTimeout))
        XCTAssertFalse(app.buttons[UIID.next].isHittable)
        XCTAssertFalse(app.buttons[UIID.favorite].isHittable)
        XCTAssertFalse(app.element(UIID.image).exists)
        XCTAssertFalse(app.element(UIID.name).exists)
        XCTAssertFalse(app.element(UIID.retry).exists)

        let favoritesTab = app.buttons[UIID.navFavorites]
        XCTAssertTrue(favoritesTab.isHittable)
        favoritesTab.tap()
        XCTAssertTrue(app.element(UIID.favoritesEmpty).waitForExistence(timeout: uiTimeout))
    }

    func testFirstCatThenNextCycles() {
        let app = XCUIApplication.launch(.success, reset: true)

        XCTAssertTrue(app.element(UIID.image).waitForExistence(timeout: uiTimeout))
        let name = app.element(UIID.name)
        waitForValue(name, CatID.milo)

        for expected in [CatID.luna, CatID.leo, CatID.milo] {
            app.buttons[UIID.next].tap()
            waitForValue(name, expected)
        }
    }

    func testFailFirstThenRetry() {
        let app = XCUIApplication.launch(.failFirst, reset: true)

        XCTAssertTrue(app.element(UIID.error).waitForExistence(timeout: uiTimeout))
        let retry = app.buttons[UIID.retry]
        XCTAssertTrue(retry.exists)
        XCTAssertFalse(app.buttons[UIID.next].isHittable)
        XCTAssertFalse(app.buttons[UIID.favorite].isHittable)

        retry.tap()
        waitForValue(app.element(UIID.name), CatID.milo)
    }

    func testDiscoveryInitiallySelected() {
        let app = XCUIApplication.launch(.success, reset: true)

        let discoveryTab = app.buttons[UIID.navDiscovery]
        XCTAssertTrue(discoveryTab.waitForExistence(timeout: uiTimeout))
        XCTAssertTrue(discoveryTab.isSelected)
        XCTAssertTrue(discoveryTab.isHittable)
        XCTAssertTrue(app.buttons[UIID.navFavorites].isHittable)
    }

    func testFavoritesAddIdempotentOrderAndRemove() {
        let app = XCUIApplication.launch(.success, reset: true)

        app.buttons[UIID.navFavorites].tap()
        XCTAssertTrue(app.element(UIID.favoritesEmpty).waitForExistence(timeout: uiTimeout))
        app.buttons[UIID.navDiscovery].tap()

        let name = app.element(UIID.name)
        waitForValue(name, CatID.milo)
        app.buttons[UIID.favorite].tap()
        app.buttons[UIID.favorite].tap()
        app.buttons[UIID.next].tap()
        waitForValue(name, CatID.luna)
        app.buttons[UIID.favorite].tap()

        app.buttons[UIID.navFavorites].tap()
        let milo = app.cells[UIID.favorite(CatID.milo)]
        let luna = app.cells[UIID.favorite(CatID.luna)]
        XCTAssertTrue(milo.waitForExistence(timeout: uiTimeout))
        XCTAssertTrue(luna.exists)
        XCTAssertEqual(milo.value as? String, CatID.milo)
        XCTAssertEqual(luna.value as? String, CatID.luna)
        XCTAssertTrue(milo.isHittable)
        XCTAssertEqual(app.cells.count, Self.twoFavorites)
        XCTAssertLessThan(milo.frame.minY, luna.frame.minY)

        app.buttons[UIID.favoriteRemove(CatID.milo)].tap()
        XCTAssertTrue(milo.waitForNonExistence(timeout: uiTimeout))
        XCTAssertTrue(luna.exists)

        app.buttons[UIID.navDiscovery].tap()
        waitForValue(name, CatID.luna)
        XCTAssertFalse(app.element(UIID.loading).exists)
    }

    func testRemoveThenResaveAppends() {
        let app = XCUIApplication.launch(.success, reset: true)
        let name = app.element(UIID.name)
        let favorite = app.buttons[UIID.favorite]

        waitForValue(name, CatID.milo)
        favorite.tap()
        app.buttons[UIID.next].tap()
        waitForValue(name, CatID.luna)
        favorite.tap()

        app.buttons[UIID.navFavorites].tap()
        let remove = app.buttons[UIID.favoriteRemove(CatID.milo)]
        XCTAssertTrue(remove.waitForExistence(timeout: uiTimeout))
        remove.tap()
        app.buttons[UIID.navDiscovery].tap()

        for expected in [CatID.leo, CatID.milo] {
            app.buttons[UIID.next].tap()
            waitForValue(name, expected)
        }
        XCTAssertEqual(favorite.label, Self.favoriteTitle)
        favorite.tap()
        XCTAssertEqual(favorite.label, Self.savedTitle)

        app.buttons[UIID.navFavorites].tap()
        let luna = app.cells[UIID.favorite(CatID.luna)]
        let milo = app.cells[UIID.favorite(CatID.milo)]
        XCTAssertTrue(milo.waitForExistence(timeout: uiTimeout))
        XCTAssertEqual(app.cells.count, Self.twoFavorites)
        XCTAssertLessThan(luna.frame.minY, milo.frame.minY)
    }

    func testTabSwitchDuringLoadingStartsNoRequest() {
        let app = XCUIApplication.launch(.success, reset: true)

        app.buttons[UIID.navFavorites].tap()
        app.buttons[UIID.navDiscovery].tap()

        let name = app.element(UIID.name)
        waitForValue(name, CatID.milo)
        let becameLuna = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", CatID.luna), object: name)
        XCTAssertEqual(XCTWaiter().wait(for: [becameLuna], timeout: uiTimeout), .timedOut)
    }

    func testFavoritesSurviveRelaunch() {
        var app = XCUIApplication.launch(.success, reset: true)
        let name = app.element(UIID.name)

        waitForValue(name, CatID.milo)
        app.buttons[UIID.favorite].tap()
        app.buttons[UIID.next].tap()
        waitForValue(name, CatID.luna)
        app.buttons[UIID.favorite].tap()
        app.terminate()

        app = XCUIApplication.launch(.success, reset: false)
        app.buttons[UIID.navFavorites].tap()
        XCTAssertTrue(app.cells[UIID.favorite(CatID.milo)].waitForExistence(timeout: uiTimeout))
        XCTAssertTrue(app.cells[UIID.favorite(CatID.luna)].exists)
        app.buttons[UIID.favoriteRemove(CatID.luna)].tap()
        app.terminate()

        app = XCUIApplication.launch(.success, reset: false)
        app.buttons[UIID.navFavorites].tap()
        XCTAssertTrue(app.cells[UIID.favorite(CatID.milo)].waitForExistence(timeout: uiTimeout))
        XCTAssertFalse(app.cells[UIID.favorite(CatID.luna)].exists)
    }

    private static let twoFavorites = 2
    private static let favoriteTitle = "Favorite"
    private static let savedTitle = "Saved"
}
