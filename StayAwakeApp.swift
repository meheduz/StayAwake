import SwiftUI

@main
struct StayAwakeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // No windows — the app lives entirely in the menu bar.
        // An empty Settings scene satisfies the Scene requirement on macOS 12.
        Settings {
            EmptyView()
        }
    }
}
