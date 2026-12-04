/// Launch configuration parsed from environment variables set by UI tests.
struct AppConfiguration: Equatable {
    enum Scenario: String, Equatable {
        case success
        case loading
        case failFirst = "fail-first"
        case none
    }

    static let scenarioKey = "CATINDER_SCENARIO"
    static let resetKey = "CATINDER_RESET"
    private static let resetEnabledValue = "1"

    let scenario: Scenario
    let shouldReset: Bool

    init(environment: [String: String]) {
        scenario = environment[Self.scenarioKey].flatMap(Scenario.init(rawValue:)) ?? .none
        shouldReset = environment[Self.resetKey] == Self.resetEnabledValue
    }

    var failFirst: Bool { scenario == .failFirst }

    @MainActor func makeService() -> FixtureCatService {
        FixtureCatService(failFirst: failFirst)
    }
}
