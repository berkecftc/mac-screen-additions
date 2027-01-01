import AppKit

/// Sağ tıklamaları bildirir, panel satırlarına yapılan sol tıklamayı Dock görmeden yakalar.
final class MouseTap {
    /// Fare olayı beklerken çağrılırlar; hemen dönmelidirler.
    var rightClicked: (CGPoint) -> Void = { _ in }
    var rowClicked: (Int) -> Void = { _ in }

    /// Açık panelin alanı ve tıklanabilen satırları, ekran koordinatlarında.
    struct HotArea {
        let frame: CGRect
        let rows: [Int: CGRect]
    }

    private let lock = NSLock()
    private var _hotArea: HotArea?
    private var _isEnabled = true
    private var swallowsNextUp = false
    private var port: CFMachPort?

    /// Panel kapalıyken nil.
    var hotArea: HotArea? {
        get { lock.withLock { _hotArea } }
        set { lock.withLock { _hotArea = newValue } }
    }

    /// Kapalıyken fare olayları uygulamaya hiç gelmez.
    var isEnabled: Bool {
        get { lock.withLock { _isEnabled } }
        set {
            lock.withLock { _isEnabled = newValue }
            if let port { CGEvent.tapEnable(tap: port, enable: newValue) }
        }
    }

    func start() -> Bool {
        let types: [CGEventType] = [.rightMouseDown, .leftMouseDown, .leftMouseUp]
        let mask = types.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        let callback: CGEventTapCallBack = { _, type, event, context in
            let tap = Unmanaged<MouseTap>.fromOpaque(context!).takeUnretainedValue()
            return tap.handle(type, event) ? nil : Unmanaged.passUnretained(event)
        }
        guard let port = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                                           eventsOfInterest: mask, callback: callback,
                                           userInfo: Unmanaged.passUnretained(self).toOpaque()) else { return false }
        self.port = port
        CGEvent.tapEnable(tap: port, enable: isEnabled)
        // Ayrı iş parçacığı: arayüz meşgulken fare takılmasın.
        let thread = Thread {
            CFRunLoopAddSource(CFRunLoopGetCurrent(), CFMachPortCreateRunLoopSource(nil, port, 0), .commonModes)
            CFRunLoopRun()
        }
        thread.qualityOfService = .userInteractive
        thread.start()
        return true
    }

    /// Olay yutulacaksa true.
    func handle(_ type: CGEventType, _ event: CGEvent) -> Bool {
        // Kapatma da sisteme "devre dışı" olayı yollatır; o zaman yeniden açılmamalı.
        guard isEnabled else { return false }
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let port { CGEvent.tapEnable(tap: port, enable: true) }
        case .rightMouseDown:
            rightClicked(event.location)
        case .leftMouseDown:
            let point = event.location, area = hotArea
            if let area, area.frame.contains(point) {
                swallowsNextUp = true
                // Başlığa ya da boşluğa tıklama yutulur, panel açık kalır.
                if let row = area.rows.first(where: { $0.value.contains(point) })?.key {
                    hotArea = nil
                    rowClicked(row)
                }
                return true
            }
            swallowsNextUp = false
            if let area {
                Log.write("panel açıkken dışına tıklandı, panele göre konum: \(point.x - area.frame.minX), \(point.y - area.frame.minY)")
            }
            if event.flags.contains(.maskControl) { rightClicked(event.location) }
        case .leftMouseUp where swallowsNextUp:
            swallowsNextUp = false
            return true
        default:
            break
        }
        return false
    }
}
