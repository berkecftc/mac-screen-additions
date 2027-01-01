import AppKit
import Core

/// Sağ tıklamadan pencerenin taşınmasına kadar olan akış.
final class Coordinator {
    private struct Offer {
        let item: DockItem
        let windows: [AppWindow]
        let entries: [MenuEntry]
        let target: Display
    }

    private let tap = MouseTap()
    private let panel: Panel
    private let work = DispatchQueue(label: "coordinator", qos: .userInteractive)
    private let lock = NSLock()
    private var generation = 0
    private var offer: Offer? // Yalnızca work kuyruğunda kullanılır.

    @MainActor
    init() { panel = Panel() }

    func start() -> Bool {
        tap.rightClicked = { [weak self] point in
            guard let self else { return }
            let current = self.advance()
            self.work.async { self.prepare(point, current) }
        }
        tap.rowClicked = { [weak self] row in
            guard let self else { return }
            _ = self.advance() // Menüyü izleyen döngü biter, sıra taşımaya gelir.
            self.work.async { self.choose(row) }
        }
        return tap.start()
    }

    func setEnabled(_ enabled: Bool) {
        tap.isEnabled = enabled
        if !enabled { _ = advance() } // Açık panel kapanır.
    }

    private func advance() -> Int { lock.withLock { generation += 1; return generation } }
    private func isCurrent(_ value: Int) -> Bool { lock.withLock { generation == value } }

    private func prepare(_ point: CGPoint, _ current: Int) {
        offer = nil
        guard isCurrent(current), let item = DockReader.item(at: point) else { return }
        let displays = DispatchQueue.main.sync { Displays.current() }
        guard displays.count > 1, let target = displays.containing(point) else {
            return Log.write("Dock ikonu tanındı; tek ekran olduğu için satır yok")
        }
        let windows = WindowCatalog.runningApps(at: item.appURL)
            .flatMap { WindowCatalog.windows(of: $0, on: displays) }
            .filter { $0.display.id != target.id }
        guard !windows.isEmpty else { return Log.write("Dock ikonu tanındı; başka ekranda penceresi yok") }
        let entries = MenuPlanner.build(titles: windows.map { $0.element.string(kAXTitleAttribute) ?? "" })

        var menuFrame: CGRect?
        waitUntil(1.5) {
            menuFrame = item.menuFrame
            return menuFrame != nil || !isCurrent(current)
        }
        guard isCurrent(current) else { return }
        guard let menuFrame else { return Log.write("Dock menüsü bulunamadı") }

        let (screen, width) = DispatchQueue.main.sync {
            (Displays.real(containing: point) ?? target.bounds, Panel.width(for: entries))
        }
        let layout = PanelLayout(entries)
        let frame = PanelPlacement.frame(height: layout.height, minWidth: width, menu: menuFrame, screen: screen)
        offer = Offer(item: item, windows: windows, entries: entries, target: target)
        DispatchQueue.main.sync { panel.show(entries, at: frame) }
        let rows = layout.rows(width: frame.width).enumerated().filter { entries[$0.offset].isClickable }
            .map { ($0.offset, $0.element.offsetBy(dx: frame.minX, dy: frame.minY)) }
        tap.hotArea = .init(frame: frame, rows: Dictionary(uniqueKeysWithValues: rows))
        Log.write("panel gösterildi, \(windows.count) pencere, menü \(menuFrame), panel \(frame)")

        while isCurrent(current), item.menu != nil { Thread.sleep(forTimeInterval: 0.05) }
        tap.hotArea = nil
        DispatchQueue.main.sync { panel.hide() }
        if isCurrent(current) { Log.write("menü kapandı, panel seçilmedi") }
    }

    private func choose(_ row: Int) {
        guard let offer else { return }
        self.offer = nil
        closeMenu(of: offer.item)
        let results = offer.entries[row].windows.map { index in
            (window: offer.windows[index], result: WindowMover.move(offer.windows[index], to: offer.target))
        }
        Log.write("taşıma: \(results.map { "\($0.result)" }.joined(separator: ", "))")
        WindowMover.bringToFront(results.filter { $0.result == .moved }.map(\.window))
        if results.contains(where: { $0.result != .moved }) { NSSound.beep() }
    }

    private func closeMenu(of item: DockItem) {
        item.menu?.perform(kAXCancelAction)
        if waitUntil(0.3, { item.menu == nil }) { return }
        Log.write("menü AXCancel ile kapanmadı, Esc gönderiliyor")
        for down in [true, false] {
            CGEvent(keyboardEventSource: nil, virtualKey: 53, keyDown: down)?.post(tap: .cghidEventTap)
        }
        waitUntil(0.5) { item.menu == nil }
    }
}
