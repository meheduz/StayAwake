import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let vsCodeBundleID = "com.microsoft.VSCode"

    private var statusItem: NSStatusItem!
    private var toggleItem: NSMenuItem!
    private let wakeLock = WakeLock()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.menu = buildMenu()

        observeVSCode()
        if isVSCodeRunning() {
            wakeLock.enable()
        }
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

    // MARK: - VS Code auto-enable

    private func observeVSCode() {
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(
            self,
            selector: #selector(workspaceAppDidLaunch(_:)),
            name: NSWorkspace.didLaunchApplicationNotification,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(workspaceAppDidTerminate(_:)),
            name: NSWorkspace.didTerminateApplicationNotification,
            object: nil
        )
    }

    private func isVSCodeRunning() -> Bool {
        NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == Self.vsCodeBundleID
        }
    }

    private func application(in notification: Notification) -> NSRunningApplication? {
        notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
    }

    @objc private func workspaceAppDidLaunch(_ notification: Notification) {
        guard application(in: notification)?.bundleIdentifier == Self.vsCodeBundleID else { return }
        wakeLock.enable()
        updateUI()
    }

    @objc private func workspaceAppDidTerminate(_ notification: Notification) {
        guard application(in: notification)?.bundleIdentifier == Self.vsCodeBundleID else { return }
        wakeLock.disable()
        updateUI()
    }
}
