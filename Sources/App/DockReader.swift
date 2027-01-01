import AppKit

/// Dock'taki bir uygulama ikonu.
struct DockItem {
    let element: AXElement
    let appURL: URL

    /// İkonun açık sağ tık menüsü; kapalıysa nil.
    var menu: AXElement? {
        element.elements(kAXChildrenAttribute).first { $0.string(kAXRoleAttribute) == kAXMenuRole }
    }

    /// Menünün görünen çerçevesi. API'nin verdiği ölçüde çevredeki gölge payı da vardır (macOS 27'de ölçüldü).
    var menuFrame: CGRect? { menu?.frame?.insetBy(dx: 13, dy: 13) }
}

enum DockReader {
    /// Noktadaki uygulama ikonu. Klasör, çöp kutusu ve küçültülmüş pencereler için nil.
    static func item(at point: CGPoint) -> DockItem? {
        guard let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first else { return nil }
        for list in AXElement.application(dock.processIdentifier).elements(kAXChildrenAttribute) {
            for item in list.elements(kAXChildrenAttribute) where item.frame?.contains(point) == true {
                guard item.string(kAXSubroleAttribute) == kAXApplicationDockItemSubrole,
                      let url = item.url(kAXURLAttribute) else { return nil }
                return DockItem(element: item, appURL: url)
            }
        }
        return nil
    }
}
