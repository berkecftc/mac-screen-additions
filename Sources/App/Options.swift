import ServiceManagement

/// Uygulama kapanınca da korunan seçenekler.
struct Options {
    var defaults = UserDefaults.standard

    var isEnabled: Bool {
        get { defaults.object(forKey: "enabled") as? Bool ?? true }
        nonmutating set { defaults.set(newValue, forKey: "enabled") }
    }
}

/// Oturum açılınca başlatma. Durumu sistem tutar; kullanıcı Sistem Ayarları'ndan da değiştirebilir.
protocol LoginItem {
    var isOn: Bool { get }
    func set(_ on: Bool) throws
}

struct SystemLoginItem: LoginItem {
    var isOn: Bool { SMAppService.mainApp.status == .enabled }

    func set(_ on: Bool) throws {
        let service = SMAppService.mainApp
        guard on else { return try service.unregister() }
        defer {
            // Kullanıcı daha önce Sistem Ayarları'ndan kapattıysa yalnızca oradan yeniden açabilir.
            if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        }
        try service.register()
    }
}
