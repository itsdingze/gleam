import SwiftUI

struct MenuBarIconView: View {
    @Environment(MenuBarViewModel.self) private var viewModel

    var body: some View {
        Image(nsImage: MenuBarStatusImage.make(isOn: viewModel.isOn, hasUpdate: viewModel.isUpdateAvailable))
            .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: LocalizedStringKey {
        switch (viewModel.isOn, viewModel.isUpdateAvailable) {
        case (true, false): "Gleam on"
        case (false, false): "Gleam off"
        case (true, true): "Gleam on, update available"
        case (false, true): "Gleam off, update available"
        }
    }
}

#if DEBUG
#Preview("On and off") {
    HStack(spacing: 24) {
        MenuBarIconView()
            .withDependencyContainer(.preview())
        MenuBarIconView()
            .withDependencyContainer(.preview(isPaused: true))
        MenuBarIconView()
            .withDependencyContainer(.preview(availableVersion: "1.2.0"))
    }
    .padding(16)
}
#endif
