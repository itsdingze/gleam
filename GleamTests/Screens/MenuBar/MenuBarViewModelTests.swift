import CoreGraphics
import Testing
@testable import Gleam

struct MenuBarViewModelTests {
    @Test func launchAtStartupReflectsLoginItemState() {
        let loginItem = MockLoginItemService(enabled: true)
        let viewModel = makeViewModel(loginItem: loginItem)

        #expect(viewModel.launchAtStartup == true)
    }

    @Test func togglingLaunchAtStartupUpdatesLoginItem() {
        let loginItem = MockLoginItemService(enabled: false)
        let viewModel = makeViewModel(loginItem: loginItem)

        viewModel.launchAtStartup = true
        #expect(loginItem.enabled == true)

        viewModel.launchAtStartup = false
        #expect(loginItem.enabled == false)
    }

    @Test func aRejectedRegistrationSnapsTheSwitchBackOff() {
        let loginItem = MockLoginItemService(enabled: false, failure: LoginItemFailure())
        let viewModel = makeViewModel(loginItem: loginItem)

        viewModel.launchAtStartup = true

        #expect(viewModel.launchAtStartup == false)
        #expect(loginItem.enabled == false)
    }

    @Test func openingTheMenuShowsALoginItemChangeMadeInSystemSettings() {
        let loginItem = MockLoginItemService(enabled: false)
        let viewModel = makeViewModel(loginItem: loginItem)

        loginItem.changeOutsideTheApp(to: true)
        viewModel.menuDidOpen()

        #expect(viewModel.launchAtStartup == true)
        #expect(loginItem.setEnabledCallCount == 0)
    }

    @Test func openingTheMenuPicksUpACameraGrantMadeInSystemSettings() async {
        let state = AppState(onboardingStep: nil, cameraPermission: .denied)
        let viewModel = makeViewModel(
            state: state,
            permission: MockCameraPermissionService(permission: .authorized)
        )

        viewModel.menuDidOpen()

        await waitUntil { state.cameraPermission == .authorized }
        #expect(viewModel.phase == .active)
    }

    @Test func autoUpdateReflectsTheUpdateServiceState() {
        let updates = MockUpdateService(automaticChecksEnabled: false)
        let viewModel = makeViewModel(updates: updates)

        #expect(viewModel.autoUpdateEnabled == false)
    }

    @Test func togglingAutoUpdateUpdatesTheUpdateService() {
        let updates = MockUpdateService(automaticChecksEnabled: false)
        let viewModel = makeViewModel(updates: updates)

        viewModel.autoUpdateEnabled = true
        #expect(updates.automaticChecksEnabled == true)

        viewModel.autoUpdateEnabled = false
        #expect(updates.automaticChecksEnabled == false)
    }

    @Test func actionUsesAccentOnlyWhenResuming() {
        let state = AppState()
        let viewModel = makeViewModel(state: state)

        state.isPaused = true
        #expect(viewModel.actionIsResume == true)

        state.isPaused = false
        #expect(viewModel.actionIsResume == false)
    }

    @Test func theUpdateButtonNamesTheVersionThatIsWaiting() {
        let upToDate = makeViewModel(updates: MockUpdateService())
        let outdated = makeViewModel(updates: MockUpdateService(availableVersion: "1.2.0"))

        #expect(upToDate.isUpdateAvailable == false)
        #expect(upToDate.updateButtonTitle == "Check for Updates…")
        #expect(outdated.isUpdateAvailable == true)
        #expect(outdated.updateButtonTitle == "Update to 1.2.0…")
    }

    @Test func theUpdateButtonAsksTheUpdateServiceToCheck() {
        let updates = MockUpdateService()
        let viewModel = makeViewModel(updates: updates)

        viewModel.checkForUpdates()

        #expect(updates.checkCount == 1)
    }

    @Test func updatesAreOfferedOnlyAfterOnboarding() {
        let state = AppState(onboardingStep: .welcome, cameraPermission: .denied)
        let viewModel = makeViewModel(state: state)
        #expect(viewModel.canCheckForUpdates == false)

        state.onboardingStep = nil
        #expect(viewModel.canCheckForUpdates == true)
    }

    @Test func aWaitingUpdateIsProminentUnlessResumeIs() {
        let state = AppState(onboardingStep: nil, cameraPermission: .authorized)
        let outdated = makeViewModel(state: state, updates: MockUpdateService(availableVersion: "1.2.0"))
        let upToDate = makeViewModel(state: state)
        #expect(outdated.isUpdateProminent == true)
        #expect(upToDate.isUpdateProminent == false)

        state.isPaused = true
        #expect(outdated.isUpdateProminent == false)

        state.cameraPermission = .denied
        #expect(outdated.isUpdateProminent == true)
    }

    @Test func pausingStopsCapture() async {
        let camera = MockCameraCaptureService()
        let state = AppState(onboardingStep: nil, cameraPermission: .authorized)
        let mirror = MirrorViewModel(
            appState: state,
            capture: camera,
            clock: ImmediateClockService()
        )
        let viewModel = makeViewModel(state: state, mirror: mirror)
        mirror.updatePointer(
            CGPoint(x: 500, y: 880),
            layout: MirrorLayout(
                screenFrame: CGRect(x: 0, y: 0, width: 1_000, height: 900),
                notchSize: CGSize(width: 180, height: 32)
            )
        )
        await waitUntil { mirror.captureState == .running }

        viewModel.togglePause()

        await waitUntil { mirror.captureState == .idle }
        #expect(mirror.captureState == .idle)
        #expect(mirror.presentation == .collapsed)
        await waitUntil { await camera.stopCount >= 1 }
        let stopCount = await camera.stopCount
        #expect(stopCount >= 1)
    }

    @Test func theMirrorCanBeShownAndHiddenFromTheMenu() {
        let state = AppState(onboardingStep: nil, cameraPermission: .authorized)
        let mirror = MirrorViewModel(
            appState: state,
            capture: MockCameraCaptureService(),
            clock: ImmediateClockService()
        )
        let viewModel = makeViewModel(state: state, mirror: mirror)

        viewModel.toggleMirror()
        #expect(viewModel.isMirrorShown == true)
        #expect(mirror.presentation == .expanded)

        viewModel.toggleMirror()
        #expect(viewModel.isMirrorShown == false)
        #expect(mirror.presentation == .collapsed)
    }

    @Test func withoutANotchThereIsNothingToPauseButSettingsStay() {
        let state = AppState(onboardingStep: nil, cameraPermission: .authorized)
        let viewModel = makeViewModel(state: state)
        #expect(viewModel.canTogglePause == true)
        #expect(viewModel.canChangeSettings == true)

        state.hasNotch = false
        #expect(viewModel.canTogglePause == false)
        #expect(viewModel.canChangeSettings == true)
        #expect(viewModel.isOn == false)
    }

    @Test func theMirrorActionIsOfferedOnlyWhileGleamIsOn() {
        let state = AppState(onboardingStep: nil, cameraPermission: .authorized)
        let viewModel = makeViewModel(state: state)
        #expect(viewModel.canShowMirror == true)

        state.isPaused = true
        #expect(viewModel.canShowMirror == false)
    }

    private func makeViewModel(
        state: AppState = AppState(),
        permission: MockCameraPermissionService = MockCameraPermissionService(permission: .authorized),
        loginItem: MockLoginItemService = MockLoginItemService(),
        updates: MockUpdateService = MockUpdateService(),
        mirror: MirrorViewModel? = nil
    ) -> MenuBarViewModel {
        MenuBarViewModel(
            appState: state,
            permission: permission,
            loginItem: loginItem,
            updates: updates,
            mirror: mirror ?? MirrorViewModel(
                appState: state,
                capture: MockCameraCaptureService(),
                clock: ImmediateClockService()
            )
        )
    }

}

private struct LoginItemFailure: Error {}
