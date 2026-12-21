import Testing
@testable import Gleam

struct UpdateLauncherTests {
    @Test func updatesWaitUntilOnboardingIsFinished() async {
        let state = AppState(onboardingStep: .welcome)
        let updates = MockUpdateService()
        let launcher = UpdateLauncher(appState: state, updates: updates)

        launcher.startAfterOnboarding()
        await yieldRepeatedly()
        #expect(updates.startCount == 0)

        state.onboardingStep = nil
        await waitUntil { updates.startCount == 1 }
    }

    @Test func updatesStartOnlyOnce() async {
        let state = AppState(onboardingStep: nil)
        let updates = MockUpdateService()
        let launcher = UpdateLauncher(appState: state, updates: updates)

        launcher.startAfterOnboarding()
        await waitUntil { updates.startCount == 1 }
        state.onboardingStep = .permission
        await yieldRepeatedly()
        state.onboardingStep = nil
        await yieldRepeatedly()

        #expect(updates.startCount == 1)
    }
}
