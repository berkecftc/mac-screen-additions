import XCTest
@testable import Core

final class PlacementTests: XCTestCase {
    private let left = Display(id: 0, bounds: CGRect(x: 0, y: 0, width: 1500, height: 1000),
                               workArea: CGRect(x: 0, y: 40, width: 1500, height: 900))
    private let right = Display(id: 1, bounds: CGRect(x: 1500, y: -200, width: 3000, height: 1840),
                                workArea: CGRect(x: 1500, y: -160, width: 3000, height: 1800))

    func testScalesResizableWindow() {
        let moved = PlacementCalculator.map(CGRect(x: 150, y: 130, width: 600, height: 450), from: left, to: right, resizable: true)
        XCTAssertEqual(moved, CGRect(x: 1800, y: 20, width: 1200, height: 900))
    }

    func testFullWorkAreaStaysFull() {
        XCTAssertEqual(PlacementCalculator.map(right.workArea, from: right, to: left, resizable: true), left.workArea)
    }

    func testFixedSizeWindowKeepsSizeAndFits() {
        let moved = PlacementCalculator.map(CGRect(x: 4000, y: 1300, width: 480, height: 300), from: right, to: left, resizable: false)
        XCTAssertEqual(moved.size, CGSize(width: 480, height: 300))
        XCTAssertTrue(left.workArea.contains(moved))
    }

    func testTooLargeFixedWindowKeepsTitleBarReachable() {
        let moved = PlacementCalculator.map(CGRect(x: 1600, y: 0, width: 2000, height: 1200), from: right, to: left, resizable: false)
        XCTAssertEqual(moved.origin, left.workArea.origin)
    }

    func testDisplayLookup() {
        let displays = [left, right]
        XCTAssertEqual(displays.containing(CGPoint(x: 1600, y: -100))?.id, 1)
        XCTAssertEqual(displays.showing(CGRect(x: 1400, y: 100, width: 600, height: 300))?.id, 1)
        XCTAssertNil(displays.showing(CGRect(x: -900, y: 100, width: 300, height: 300)))
    }

    func testPanelGoesAboveMenu() {
        let menu = CGRect(x: 700, y: 600, width: 200, height: 300)
        XCTAssertEqual(PanelPlacement.frame(height: 34, minWidth: 180, menu: menu, screen: left.bounds),
                       CGRect(x: 700, y: 560, width: 200, height: 34))
    }

    func testPanelAvoidsMenuWhenNoRoomAboveOrOffScreen() {
        for menu in [CGRect(x: 700, y: 10, width: 200, height: 300), CGRect(x: 700, y: 5, width: 200, height: 990),
                     CGRect(x: 1400, y: 600, width: 100, height: 300)] {
            let panel = PanelPlacement.frame(height: 34, minWidth: 180, menu: menu, screen: left.bounds)
            XCTAssertFalse(panel.intersects(menu))
            XCTAssertTrue(left.bounds.contains(panel))
        }
    }
}
