import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var toggleItem: NSMenuItem!
    private let wakeLock = WakeLock()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.menu = buildMenu()
        updateUI()
    }

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()

        toggleItem = NSMenuItem(
            title: "Enable keep awake",
            action: #selector(toggleKeepAwake),
            keyEquivalent: "k"
        )
        toggleItem.target = self
        menu.addItem(toggleItem)

        menu.addItem(.separator())

        menu.addItem(NSMenuItem(
            title: "Quit",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        ))

        return menu
    }

    @objc private func toggleKeepAwake() {
        if wakeLock.isActive {
            wakeLock.disable()
        } else {
            wakeLock.enable()
        }
        updateUI()
    }

    private func updateUI() {
        let symbolName = wakeLock.isActive ? "sun.max.fill" : "moon.fill"
        statusItem.button?.image = NSImage(
            systemSymbolName: symbolName,
            accessibilityDescription: wakeLock.isActive ? "StayAwake: active" : "StayAwake: inactive"
        )
        toggleItem.title = wakeLock.isActive ? "Disable keep awake" : "Enable keep awake"
    }
}
