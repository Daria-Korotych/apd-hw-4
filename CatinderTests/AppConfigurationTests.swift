import XCTest
@testable import Catinder

final class AppConfigurationTests: XCTestCase {
    private let scenarioKey = AppConfiguration.scenarioKey
    private let resetKey = AppConfiguration.resetKey
    private let successValue = "success"
    private let loadingValue = "loading"
    private let failFirstValue = "fail-first"
    private let resetOn = "1"
    private let resetOff = "0"
    private let resetTruthyWord = "true"

    func testFailFirstScenarioFailsFirst() {
        let config = AppConfiguration(environment: [scenarioKey: failFirstValue])
        XCTAssertTrue(config.failFirst)
        XCTAssertEqual(config.scenario, .failFirst)
    }

    func testSuccessAndLoadingDoNotFailFirst() {
        for value in [successValue, loadingValue] {
            XCTAssertFalse(AppConfiguration(environment: [scenarioKey: value]).failFirst, value)
        }
    }

    func testEmptyEnvironmentUsesDefault() {
        let config = AppConfiguration(environment: [:])
        XCTAssertEqual(config.scenario, .none)
        XCTAssertFalse(config.failFirst)
        XCTAssertFalse(config.shouldReset)
    }

    func testResetOnlyForOne() {
        XCTAssertTrue(AppConfiguration(environment: [resetKey: resetOn]).shouldReset)
        XCTAssertFalse(AppConfiguration(environment: [resetKey: resetOff]).shouldReset)
        XCTAssertFalse(AppConfiguration(environment: [resetKey: resetTruthyWord]).shouldReset)
        XCTAssertFalse(AppConfiguration(environment: [:]).shouldReset)
    }
}
