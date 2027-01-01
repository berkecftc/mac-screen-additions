import AppKit

/// Menü çubuğu simgesinin menüsü.
@MainActor
final class StatusMenu: NSObject, NSMenuDelegate {
    let menu = NSMenu()
    var enabledChanged: (Bool) -> Void = { _ in }

    private let options: Options
    private let loginItem: LoginItem
    private let waiting = NSMenuItem(title: "Erişilebilirlik izni bekleniyor", action: nil, keyEquivalent: "")
    private let openSettings = NSMenuItem(title: "Erişilebilirlik Ayarlarını Aç", action: #selector(openAccessibility), keyEquivalent: "")
    private let permissionEnd = NSMenuItem.separator()
    private let enabled = NSMenuItem(title: "Etkin", action: #selector(toggleEnabled), keyEquivalent: "")
    private let login = NSMenuItem(title: "Girişte başlat", action: #selector(toggleLogin), keyEquivalent: "")

    init(options: Options, loginItem: LoginItem) {
        (self.options, self.loginItem) = (options, loginItem)
        super.init()
        for item in [openSettings, enabled, login] { item.target = self }
        menu.items = [waiting, openSettings, permissionEnd, enabled, login, .separator()]
        if Displays.simulatesTwo {
            menu.addItem(withTitle: "İki ekran taklidi", action: nil, keyEquivalent: "")
        }
        menu.addItem(withTitle: "Çıkış", action: #selector(NSApplication.terminate), keyEquivalent: "q")
        menu.delegate = self
        refresh()
    }

    func permissionGranted() {
        for item in [waiting, openSettings, permissionEnd] { item.isHidden = true }
    }

    func menuNeedsUpdate(_ menu: NSMenu) { refresh() }

    private func refresh() {
        enabled.state = options.isEnabled ? .on : .off
        login.state = loginItem.isOn ? .on : .off
    }

    @objc private func toggleEnabled() {
        options.isEnabled.toggle()
        enabledChanged(options.isEnabled)
        refresh()
    }

    @objc private func toggleLogin() {
        let on = !loginItem.isOn
        do {
            try loginItem.set(on)
            Log.write("girişte başlat: \(loginItem.isOn)")
        } catch {
            Log.write("girişte başlat değiştirilemedi: \(error.localizedDescription)")
            NSSound.beep()
        }
        refresh()
    }

    @objc private func openAccessibility() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }
}
