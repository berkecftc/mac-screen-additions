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

        place(element, desired, resizable: resizable)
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

    // Uygulama yeni ekrana geçtiğini ancak olaylarını işleyince fark eder; o ana kadar boyutu eski ekrana göre kırpar.
    // Bu yüzden istenen yer tutana ya da sonuç artık değişmeyene (en küçük boyut gibi) kadar yeniden denenir.
    private static func place(_ element: AXElement, _ desired: CGRect, resizable: Bool) {
        var last: CGRect?, unchanged = 0
        waitUntil(1, every: 0.05) {
            element.set(position: desired.origin)
            if resizable { element.set(size: desired.size) }
            guard let frame = element.frame else { return true }
            unchanged = frame == last ? unchanged + 1 : 0
            last = frame
            let fits = abs(frame.minX - desired.minX) <= 1 && abs(frame.minY - desired.minY) <= 1
                && (!resizable || abs(frame.width - desired.width) <= 1 && abs(frame.height - desired.height) <= 1)
            return fits || unchanged >= 4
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
        // Ana iş parçacığında (testler) olaylar işlenmeye devam etmeli.
        if Thread.isMainThread { RunLoop.main.run(until: Date() + interval) }
        else { Thread.sleep(forTimeInterval: interval) }
    } while ProcessInfo.processInfo.systemUptime < end
    return condition()
}
