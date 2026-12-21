import Combine
import SwiftUI

struct MenuBarView: View {
    @Environment(MenuBarViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(spacing: 16) {
            if case .noNotch = viewModel.phase {
                Text("Gleam lives in the notch, and none of your displays has one. If your MacBook is closed, open it.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            } else if case .onboarding = viewModel.phase {
                Text("Finish the setup to turn Gleam on.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            } else if case .unavailable = viewModel.phase {
                Text("Camera permission is required to use Gleam.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Open System Settings", systemImage: "gear", action: viewModel.openSystemSettings)
                    .buttonStyle(.bordered)
                    .controlSize(.extraLarge)
            }

            if viewModel.canTogglePause {
                if viewModel.actionIsResume {
                    pauseToggleButton.buttonStyle(.borderedProminent)
                } else {
                    pauseToggleButton.buttonStyle(.bordered)
                }
            }

            if viewModel.canChangeSettings {
                Divider()

                settingToggle("Launch at startup", isOn: $viewModel.launchAtStartup)
                settingToggle("Auto-check for updates", isOn: $viewModel.autoUpdateEnabled)
            }

            Divider()

            if viewModel.canCheckForUpdates {
                if viewModel.isUpdateProminent {
                    updateButton.buttonStyle(.borderedProminent)
                } else {
                    updateButton.buttonStyle(.bordered)
                }
            }

            HStack {
                Text(viewModel.versionLabel)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Quit", action: viewModel.quit)
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .keyboardShortcut("q")
            }
        }
        .padding(16)
        .frame(width: 240)
        .onAppear(perform: viewModel.menuDidOpen)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            viewModel.menuDidOpen()
        }
    }

    private func settingToggle(_ title: LocalizedStringKey, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.switch)
        .controlSize(.small)
    }

    private var updateButton: some View {
        Button {
            dismiss()
            viewModel.checkForUpdates()
        } label: {
            Text(viewModel.updateButtonTitle)
                .frame(maxWidth: .infinity)
        }
        .controlSize(.large)
    }

    private var pauseToggleButton: some View {
        Button {
            viewModel.togglePause()
        } label: {
            Text(viewModel.actionTitle)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
        }
        .controlSize(.extraLarge)
        .buttonBorderShape(.roundedRectangle)
        .accessibilityActions {
            if viewModel.canShowMirror {
                Button(viewModel.mirrorActionTitle, action: viewModel.toggleMirror)
            }
        }
    }
}

#if DEBUG
#Preview("On") {
    MenuBarView()
        .withDependencyContainer(.preview())
}

#Preview("Paused") {
    MenuBarView()
        .withDependencyContainer(.preview(isPaused: true))
}

#Preview("Update available") {
    MenuBarView()
        .withDependencyContainer(.preview(availableVersion: "1.2.0"))
}

#Preview("No notch") {
    let container = DependencyContainer.preview()
    let _ = container.appState.hasNotch = false

    MenuBarView()
        .withDependencyContainer(container)
}

#Preview("Camera denied") {
    MenuBarView()
        .withDependencyContainer(.preview(cameraPermission: .denied))
}
#endif
