import AppKit

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let coordinator = Coordinator()
    private let status = NSMenuItem(title: "Erişilebilirlik izni bekleniyor", action: nil, keyEquivalent: "")
    private let openSettings = NSMenuItem(title: "Erişilebilirlik Ayarlarını Aç", action: #selector(openAccessibility), keyEquivalent: "")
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
        let menu = NSMenu()
        openSettings.target = self
        menu.items = [status, openSettings, .separator(),
                      NSMenuItem(title: "Çıkış", action: #selector(NSApplication.terminate), keyEquivalent: "q")]
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "rectangle.on.rectangle", accessibilityDescription: "Mac Screen Additions")
        item.menu = menu
        statusItem = item

        let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        Log.write("başladı, izin: \(AXIsProcessTrustedWithOptions(prompt)), iki ekran taklidi: \(Displays.simulatesTwo)")
        if !startIfAllowed() {
            permissionTimer = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { _ = self?.startIfAllowed() }
            }
        }
    }

    private func startIfAllowed() -> Bool {
        guard AXIsProcessTrusted(), coordinator.start() else { return false }
        permissionTimer?.invalidate()
        status.title = Displays.simulatesTwo ? "Etkin (iki ekran taklidi)" : "Etkin"
        openSettings.isHidden = true
        Log.write("etkin")
        return true
    }

    @objc private func openAccessibility() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }
}
