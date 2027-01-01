import CoreGraphics
import XCTest
@testable import MacScreenAdditions

final class MouseTapTests: XCTestCase {
    private let area = MouseTap.HotArea(frame: CGRect(x: 0, y: 0, width: 150, height: 30),
                                        rows: [2: CGRect(x: 0, y: 0, width: 100, height: 30)])

    private func event(_ type: CGEventType, _ x: CGFloat, _ flags: CGEventFlags = []) -> CGEvent {
        let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: CGPoint(x: x, y: 10), mouseButton: .left)!
        event.flags = flags
        return event
    }

    func testPanelClickIsSwallowedOnce() {
        let tap = MouseTap()
        var clicks = 0
        tap.rowClicked = { XCTAssertEqual($0, 2); clicks += 1 }
        tap.hotArea = area
        XCTAssertTrue(tap.handle(.leftMouseDown, event(.leftMouseDown, 50)))
        XCTAssertTrue(tap.handle(.leftMouseUp, event(.leftMouseUp, 50)))
        // İkinci tıklama (çift tık) pencereyi yeniden taşımaz ve uygulamalara normal ulaşır.
        XCTAssertFalse(tap.handle(.leftMouseDown, event(.leftMouseDown, 50)))
        XCTAssertFalse(tap.handle(.leftMouseUp, event(.leftMouseUp, 50)))
        XCTAssertEqual(clicks, 1)
    }

    func testOtherClicksPassThrough() {
        let tap = MouseTap()
        var rightClicks = 0
        tap.rightClicked = { _ in rightClicks += 1 }
        tap.hotArea = area
        XCTAssertFalse(tap.handle(.leftMouseDown, event(.leftMouseDown, 200)))
        XCTAssertFalse(tap.handle(.rightMouseDown, event(.rightMouseDown, 200)))
        XCTAssertFalse(tap.handle(.leftMouseDown, event(.leftMouseDown, 200, .maskControl)))
        XCTAssertEqual(rightClicks, 2)
    }

    func testHeaderClickIsSwallowedAndPanelStaysOpen() {
        let tap = MouseTap()
        tap.rowClicked = { _ in XCTFail("Başlık tıklanamaz") }
        tap.hotArea = area
        XCTAssertTrue(tap.handle(.leftMouseDown, event(.leftMouseDown, 120)))
        XCTAssertTrue(tap.handle(.leftMouseUp, event(.leftMouseUp, 120)))
        XCTAssertNotNil(tap.hotArea)
    }

    func testDisabledTapIgnoresClicks() {
        let tap = MouseTap()
        tap.rightClicked = { _ in XCTFail("Kapalıyken bildirilmemeli") }
        tap.rowClicked = { _ in XCTFail("Kapalıyken bildirilmemeli") }
        tap.hotArea = area
        tap.isEnabled = false
        XCTAssertFalse(tap.handle(.rightMouseDown, event(.rightMouseDown, 200)))
        XCTAssertFalse(tap.handle(.leftMouseDown, event(.leftMouseDown, 50)))
    }
}
