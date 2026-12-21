import SwiftUI

struct CameraUnavailableView: View {
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("The camera won't wake up", systemImage: "video.slash.fill")
        } description: {
            Text("Give it another nudge. Still asleep? Quit other apps that use the camera.")
        } actions: {
            Button("Try Again", action: retry)
                .buttonStyle(.borderedProminent)
                .controlSize(.extraLarge)
                .environment(\.appearsActive, true)
        }
    }
}

#if DEBUG
#Preview {
    CameraUnavailableView {}
        .frame(width: 360, height: 360)
        .background(Color.black)
}
#endif
