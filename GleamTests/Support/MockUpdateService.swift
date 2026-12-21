@testable import Gleam

@MainActor
final class MockUpdateService: UpdateService {
    let availableVersion: String?
    private(set) var automaticChecksEnabled: Bool
    private(set) var startCount = 0
    private(set) var checkCount = 0

    init(automaticChecksEnabled: Bool = true, availableVersion: String? = nil) {
        self.automaticChecksEnabled = automaticChecksEnabled
        self.availableVersion = availableVersion
    }

    func isAutomaticCheckEnabled() -> Bool {
        automaticChecksEnabled
    }

    func setAutomaticCheckEnabled(_ enabled: Bool) {
        automaticChecksEnabled = enabled
    }

    func start() {
        startCount += 1
    }

    func checkForUpdates() {
        checkCount += 1
    }
}
