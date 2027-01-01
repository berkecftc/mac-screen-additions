import XCTest
@testable import Core

final class MenuPlannerTests: XCTestCase {
    func testNoWindowNoRows() {
        XCTAssertEqual(MenuPlanner.build(titles: []), [])
    }

    func testSingleWindowIsOneAction() {
        let entries = MenuPlanner.build(titles: ["Rapor"])
        XCTAssertEqual(entries.map(\.kind), [.action])
        XCTAssertEqual(entries[0].windows, [0])
    }

    func testWindowsAreListedByNameWithAllAtTheEnd() {
        let entries = MenuPlanner.build(titles: ["Rapor", "", "Rapor"])
        XCTAssertEqual(entries.map(\.kind), [.header, .window, .window, .window, .all])
        XCTAssertEqual(entries.map(\.text), ["Bu ekrana getir", "Rapor", "Adsız pencere", "Rapor", "Tümünü getir"])
        XCTAssertEqual(entries.map(\.windows), [[], [0], [1], [2], [0, 1, 2]])
    }

    func testLongListIsShortenedButAllBringsEverything() {
        let entries = MenuPlanner.build(titles: (1...11).map { "P\($0)" })
        XCTAssertEqual(entries.filter { $0.kind == .window }.count, MenuPlanner.maxListedWindows)
        XCTAssertEqual(entries.first { $0.kind == .more }?.text, "+3 pencere daha")
        XCTAssertFalse(entries.first { $0.kind == .more }!.isClickable)
        XCTAssertEqual(entries.last?.windows.count, 11)
    }

    func testLayoutFitsRowsWithoutOverlap() {
        XCTAssertEqual(PanelLayout(MenuPlanner.build(titles: ["A"])).height, 32)
        let layout = PanelLayout(MenuPlanner.build(titles: ["A", "B"]))
        let rows = layout.rows(width: 200)
        for (upper, lower) in zip(rows, rows.dropFirst()) { XCTAssertLessThanOrEqual(upper.maxY, lower.minY) }
        XCTAssertEqual(rows.last!.maxY + PanelLayout.padding, layout.height)
        XCTAssertTrue((rows[2].maxY...rows[3].minY).contains(layout.separatorY!))
    }
}
