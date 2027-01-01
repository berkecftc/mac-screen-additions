import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let options = Options()
    private let coordinator = Coordinator()
    private lazy var statusMenu = StatusMenu(options: options, loginItem: SystemLoginItem())
    private var statusItem: NSStatusItem?
    private var permissionTimer: Timer?

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "rectangle.on.rectangle", accessibilityDescription: "Mac Screen Additions")
        item.menu = statusMenu.menu
        statusItem = item
        statusMenu.enabledChanged = { [weak self] in self?.apply(enabled: $0) }
        apply(enabled: options.isEnabled)

        let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        Log.write("başladı, izin: \(AXIsProcessTrustedWithOptions(prompt)), iki ekran taklidi: \(Displays.simulatesTwo)")
        if !startIfAllowed() {
            permissionTimer = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { _ = self?.startIfAllowed() }
            }
        }
    }

    private func apply(enabled: Bool) {
        coordinator.setEnabled(enabled)
        statusItem?.button?.appearsDisabled = !enabled
        Log.write(enabled ? "etkin" : "devre dışı")
    }

    private func startIfAllowed() -> Bool {
        guard AXIsProcessTrusted(), coordinator.start() else { return false }
        permissionTimer?.invalidate()
        statusMenu.permissionGranted()
        Log.write("izin algılandı")
        return true
    }
}
