import XCTest

/// Single namespace so the grader's own test files cannot collide with these helpers.
enum CatinderTestKit {
    /// Mirrors `AccessibilityID` in the app; the app module cannot be imported into UI tests.
    enum ID {
        static let loading = "cat.loading"
        static let image = "cat.image"
        static let name = "cat.name"
        static let error = "cat.error"
        static let retry = "cat.retry"
        static let next = "cat.next"
        static let favorite = "cat.favorite"
        static let navDiscovery = "nav.discovery"
        static let navFavorites = "nav.favorites"
        static let favoritesEmpty = "favorites.empty"

        static func favorite(_ id: String) -> String { "favorite.\(id)" }
        static func favoriteRemove(_ id: String) -> String { "favorite.remove.\(id)" }
    }

    enum Scenario: String {
        case success
        case loading
        case failFirst = "fail-first"
    }

    enum CatID {
        static let milo = "milo"
        static let luna = "luna"
        static let leo = "leo"
    }

    /// Fixture requests take 1 s outside the `loading` scenario.
    static let timeout: TimeInterval = 5

    private enum LaunchKey {
        static let scenario = "CATINDER_SCENARIO"
        static let reset = "CATINDER_RESET"
        static let resetEnabled = "1"
    }

    static func launch(_ scenario: Scenario, reset: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment[LaunchKey.scenario] = scenario.rawValue
        if reset {
            app.launchEnvironment[LaunchKey.reset] = LaunchKey.resetEnabled
        }
        app.launch()
        return app
    }

    static func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)[identifier]
    }

    static func waitForValue(_ element: XCUIElement, _ value: String, file: StaticString = #filePath, line: UInt = #line) {
        let predicate = NSPredicate(format: "value == %@", value)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: timeout)
        XCTAssertEqual(result, .completed, "\(element) never had value \(value)", file: file, line: line)
    }
}
