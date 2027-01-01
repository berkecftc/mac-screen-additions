import ApplicationServices

/// Erişilebilirlik API'si için ince sarmalayıcı.
struct AXElement {
    let raw: AXUIElement

    static func application(_ pid: pid_t) -> AXElement {
        let element = AXUIElementCreateApplication(pid)
        // Donmuş bir uygulama akışı kilitlemesin.
        AXUIElementSetMessagingTimeout(element, 1)
        return AXElement(raw: element)
    }

    private func value(_ name: String) -> CFTypeRef? {
        var result: CFTypeRef?
        return AXUIElementCopyAttributeValue(raw, name as CFString, &result) == .success ? result : nil
    }

    func elements(_ name: String) -> [AXElement] {
        (value(name) as? [AXUIElement] ?? []).map(AXElement.init)
    }

    func string(_ name: String) -> String? { value(name) as? String }
    func bool(_ name: String) -> Bool { value(name) as? Bool ?? false }
    func url(_ name: String) -> URL? { value(name) as? URL }

    var frame: CGRect? {
        guard let position = value(kAXPositionAttribute), let size = value(kAXSizeAttribute),
              CFGetTypeID(position) == AXValueGetTypeID(), CFGetTypeID(size) == AXValueGetTypeID() else { return nil }
        var rect = CGRect.zero
        guard AXValueGetValue(position as! AXValue, .cgPoint, &rect.origin),
              AXValueGetValue(size as! AXValue, .cgSize, &rect.size) else { return nil }
        return rect
    }

    func isSettable(_ name: String) -> Bool {
        var settable: DarwinBoolean = false
        return AXUIElementIsAttributeSettable(raw, name as CFString, &settable) == .success && settable.boolValue
    }

    @discardableResult
    func set(_ name: String, _ value: Bool) -> AXError {
        AXUIElementSetAttributeValue(raw, name as CFString, value as CFBoolean)
    }

    @discardableResult
    func set(position: CGPoint) -> AXError {
        var point = position
        return AXUIElementSetAttributeValue(raw, kAXPositionAttribute as CFString, AXValueCreate(.cgPoint, &point)!)
    }

    @discardableResult
    func set(size: CGSize) -> AXError {
        var size = size
        return AXUIElementSetAttributeValue(raw, kAXSizeAttribute as CFString, AXValueCreate(.cgSize, &size)!)
    }

    @discardableResult
    func perform(_ action: String) -> AXError { AXUIElementPerformAction(raw, action as CFString) }
}
