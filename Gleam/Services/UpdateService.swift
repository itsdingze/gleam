@MainActor
protocol UpdateService: AnyObject {
    var availableVersion: String? { get }

    func isAutomaticCheckEnabled() -> Bool
    func setAutomaticCheckEnabled(_ enabled: Bool)
    func start()
    func checkForUpdates()
}
