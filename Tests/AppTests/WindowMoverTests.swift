import AppKit
import Core
import XCTest
@testable import MacScreenAdditions

/// Gerçek bir pencere açar. Uygulama kendi pencerelerine izin olmadan erişebildiği için Erişilebilirlik izni gerekmez.
@MainActor
final class WindowMoverTests: XCTestCase {
    private func openWindow(_ style: NSWindow.StyleMask) throws -> (NSWindow, AppWindow, Display) {
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApplication.shared.finishLaunching() // Öncesinde pencereler erişilebilirlik listesine girmez.
        let real = try XCTUnwrap(NSScreen.screens.first)
        let halves = Displays.halves(Display(id: 0, bounds: Displays.flip(real.frame), workArea: Displays.flip(real.visibleFrame)))
        let (target, source) = (halves[0], halves[1])
        let start = CGRect(x: source.workArea.minX + 60, y: source.workArea.minY + 80, width: 320, height: 240)
        let window = NSWindow(contentRect: .zero, styleMask: style, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.setFrame(Displays.flip(start), display: true)
        window.orderFrontRegardless()
        addTeardownBlock { @MainActor in window.close() }
        RunLoop.main.run(until: Date() + 0.3)
        let found = WindowCatalog.windows(of: .current, on: halves)
        return (window, try XCTUnwrap(found.first { $0.element.frame == start }), target)
    }

    func testMovesRealWindowToOtherDisplay() throws {
        let (window, info, target) = try openWindow([.titled, .resizable])
        XCTAssertEqual(info.display.id, 1)
        XCTAssertEqual(WindowMover.move(info, to: target), .moved)
        let frame = Displays.flip(window.frame)
        XCTAssertEqual(frame.minX, target.workArea.minX + 60, accuracy: 2)
        XCTAssertTrue(target.workArea.contains(frame))
    }

    func testFixedSizeWindowKeepsSize() throws {
        let (window, info, target) = try openWindow([.titled])
        XCTAssertEqual(WindowMover.move(info, to: target), .moved)
        XCTAssertEqual(window.frame.size, NSSize(width: 320, height: 240))
    }

    func testMovesAllAndKeepsOrder() throws {
        let (back, backInfo, target) = try openWindow([.titled, .resizable])
        back.setFrameOrigin(NSPoint(x: back.frame.minX + 30, y: back.frame.minY - 30))
        let (front, frontInfo, _) = try openWindow([.titled, .resizable])
        front.title = "Öndeki"
        XCTAssertEqual(frontInfo.element.string(kAXTitleAttribute), "Öndeki")

        let all = [frontInfo, backInfo]
        XCTAssertEqual(all.map { WindowMover.move($0, to: target) }, [.moved, .moved])
        WindowMover.bringToFront(all)
        RunLoop.main.run(until: Date() + 0.3)
        XCTAssertTrue([front, back].allSatisfy { target.workArea.contains(Displays.flip($0.frame)) })
        let order = NSWindow.windowNumbers(options: [])?.map(\.intValue) ?? []
        XCTAssertLessThan(try XCTUnwrap(order.firstIndex(of: front.windowNumber)), try XCTUnwrap(order.firstIndex(of: back.windowNumber)))
    }

    /// İki gerçek ekran ister; farklı çözünürlük ve ölçek arasında gidip gelir.
    func testMovesBetweenRealDisplays() throws {
        let displays = Displays.current()
        try XCTSkipIf(displays.count < 2, "İkinci ekran bağlı değil")
        let (window, _, _) = try openWindow([.titled, .resizable, .miniaturizable])
        for (from, to) in [(displays[0], displays[1]), (displays[1], displays[0])] {
            let start = CGRect(x: from.workArea.minX + from.workArea.width / 4, y: from.workArea.minY + from.workArea.height / 4,
                               width: (from.workArea.width / 2).rounded(), height: (from.workArea.height / 2).rounded())
            window.setFrame(Displays.flip(start), display: true)
            RunLoop.main.run(until: Date() + 0.3)
            let info = try XCTUnwrap(WindowCatalog.windows(of: .current, on: displays).first { $0.display.id == from.id })
            XCTAssertEqual(WindowMover.move(info, to: to), .moved)

            let moved = Displays.flip(window.frame), area = to.workArea
            XCTAssertTrue(area.contains(moved))
            XCTAssertEqual(moved.width, area.width / 2, accuracy: 2)
            XCTAssertEqual(moved.height, area.height / 2, accuracy: 2)
            XCTAssertEqual(moved.minX, area.minX + area.width / 4, accuracy: 2)
            XCTAssertEqual(moved.minY, area.minY + area.height / 4, accuracy: 2)
        }
    }
}
