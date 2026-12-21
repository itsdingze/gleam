import Observation

@MainActor
final class UpdateLauncher {
    private let appState: AppState
    private let updates: any UpdateService
    private var task: Task<Void, Never>?

    init(appState: AppState, updates: any UpdateService) {
        self.appState = appState
        self.updates = updates
    }

    func startAfterOnboarding() {
        guard task == nil else { return }
        task = Task { [appState, updates] in
            for await step in Observations({ appState.onboardingStep }) where step == nil {
                updates.start()
                return
            }
        }
    }

    isolated deinit {
        task?.cancel()
    }
}
