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
}
