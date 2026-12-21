import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let container = DependencyContainer()

    private var panelController: NotchPanelController?
    private var updateLauncher: UpdateLauncher?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard isRunningAsTestHost == false else { return }

        let panelController = NotchPanelController(
            appState: container.appState,
            mirrorViewModel: container.mirrorViewModel,
            onboardingViewModel: container.onboardingViewModel
        )
        self.panelController = panelController
        panelController.start()

        let updateLauncher = UpdateLauncher(appState: container.appState, updates: container.updateService)
        self.updateLauncher = updateLauncher
        updateLauncher.startAfterOnboarding()
    }

    func applicationWillTerminate(_ notification: Notification) {
        panelController?.stop()
    }

    private var isRunningAsTestHost: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }
}
