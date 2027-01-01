import AppKit
import Core

struct AppWindow {
    let app: NSRunningApplication
    let element: AXElement
    let display: Display
}

enum WindowCatalog {
    /// Uygulamanın pencereleri, önden arkaya. Diğer masaüstlerindeki (Space) pencereler genellikle gelmez.
    static func windows(of app: NSRunningApplication, on displays: [Display]) -> [AppWindow] {
        AXElement.application(app.processIdentifier).elements(kAXWindowsAttribute).compactMap { window in
            guard let subrole = window.string(kAXSubroleAttribute),
                  [kAXStandardWindowSubrole, kAXDialogSubrole].contains(subrole),
                  let frame = window.frame, let display = displays.showing(frame) else { return nil }
            return AppWindow(app: app, element: window, display: display)
        }
    }

    static func runningApps(at url: URL) -> [NSRunningApplication] {
        let path = url.resolvingSymlinksInPath().path
        return NSWorkspace.shared.runningApplications.filter { $0.bundleURL?.resolvingSymlinksInPath().path == path }
    }
}

enum MoveResult: Equatable { case moved, refused, gone }

enum WindowMover {
    private static let fullScreen = "AXFullScreen"

    /// Pencereyi hedef ekrana taşır; tam ekransa orada yeniden tam ekran yapar. Bekletebilir.
    static func move(_ window: AppWindow, to target: Display) -> MoveResult {
        let element = window.element
        if element.bool(kAXMinimizedAttribute) {
            element.set(kAXMinimizedAttribute, false)
            waitUntil(1) { !element.bool(kAXMinimizedAttribute) }
        }
        let wasFullScreen = element.bool(fullScreen)
        if wasFullScreen {
            element.set(fullScreen, false)
            waitUntil(3) { !element.bool(fullScreen) }
            settle(element)
        }

        guard let frame = element.frame else { return .gone }
        guard element.isSettable(kAXPositionAttribute) else { return .refused }
        let resizable = element.isSettable(kAXSizeAttribute)
        let desired = PlacementCalculator.map(frame, from: window.display, to: target, resizable: resizable)

        // Boyut, pencerenin o an bulunduğu ekrana göre kırpılabilir; yeni ekrana geçince yeniden verilir.
        for _ in 0..<2 {
            element.set(position: desired.origin)
            if resizable { element.set(size: desired.size) }
        }
        // En küçük boyutu olan pencereler istenenden büyük kalabilir.
        guard var placed = element.frame else { return .gone }
        let inside = PlacementCalculator.keepInside(placed, target.workArea)
        if inside.origin != placed.origin {
            element.set(position: inside.origin)
            placed = element.frame ?? placed
        }
        guard target.bounds.contains(CGPoint(x: placed.midX, y: placed.minY + 1)) else { return .refused }
        if wasFullScreen { element.set(fullScreen, true) }
        return .moved
    }

    /// Pencereleri aralarındaki sırayı koruyarak öne getirir; ilk pencere en üstte kalır.
    static func bringToFront(_ windows: [AppWindow]) {
        for window in windows.reversed() {
            window.element.set(kAXMainAttribute, true)
            window.element.perform(kAXRaiseAction)
        }
        if let first = windows.first {
            AXElement.application(first.app.processIdentifier).set(kAXFrontmostAttribute, true)
        }
    }

    // Tam ekrandan çıkış canlandırması sürerken verilen konum geçersiz kalır.
    private static func settle(_ element: AXElement) {
        var last = element.frame
        waitUntil(2, every: 0.15) {
            defer { last = element.frame }
            return element.frame == last
        }
    }
}

/// Koşul sağlanınca ya da süre dolunca döner; koşulun sonucunu verir.
@discardableResult
func waitUntil(_ seconds: TimeInterval, every interval: TimeInterval = 0.03, _ condition: () -> Bool) -> Bool {
    let end = ProcessInfo.processInfo.systemUptime + seconds
    repeat {
        if condition() { return true }
        Thread.sleep(forTimeInterval: interval)
    } while ProcessInfo.processInfo.systemUptime < end
    return condition()
}
