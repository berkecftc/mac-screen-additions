import AppKit
import XCTest
@testable import MacScreenAdditions

@MainActor
final class StatusMenuTests: XCTestCase {
    private final class FakeLoginItem: LoginItem {
        var isOn = false
        var fails = false
        func set(_ on: Bool) throws {
            if fails { throw CocoaError(.featureUnsupported) }
            isOn = on
        }
    }

    private let login = FakeLoginItem()
    private let suite = "StatusMenuTests"
    private lazy var options = Options(defaults: UserDefaults(suiteName: suite)!)
    private lazy var status = StatusMenu(options: options, loginItem: login)

    // Menü eylemlerini NSApplication iletir.
    override func setUp() async throws { _ = NSApplication.shared }
    override func tearDown() async throws { UserDefaults().removePersistentDomain(forName: suite) }

    private func item(_ title: String) throws -> NSMenuItem { try XCTUnwrap(status.menu.item(withTitle: title)) }
    private func click(_ title: String) throws { status.menu.performActionForItem(at: status.menu.index(of: try item(title))) }

    func testEnabledIsOnByDefaultAndRemembered() throws {
        var changes: [Bool] = []
        status.enabledChanged = { changes.append($0) }
        XCTAssertEqual(try item("Etkin").state, .on)
        try click("Etkin")
        XCTAssertEqual(try item("Etkin").state, .off)
        XCTAssertFalse(Options(defaults: UserDefaults(suiteName: suite)!).isEnabled)
        try click("Etkin")
        XCTAssertEqual(changes, [false, true])
    }

    func testLoginToggleShowsRealState() throws {
        try click("Girişte başlat")
        XCTAssertTrue(login.isOn)
        XCTAssertEqual(try item("Girişte başlat").state, .on)
        // Sistem Ayarları'ndan kapatılırsa menü açılırken fark edilir.
        login.isOn = false
        status.menuNeedsUpdate(status.menu)
        XCTAssertEqual(try item("Girişte başlat").state, .off)
        login.fails = true
        try click("Girişte başlat")
        XCTAssertEqual(try item("Girişte başlat").state, .off)
    }

    func testPermissionRowsDisappear() throws {
        XCTAssertFalse(try item("Erişilebilirlik izni bekleniyor").isHidden)
        status.permissionGranted()
        XCTAssertTrue(try item("Erişilebilirlik izni bekleniyor").isHidden)
        XCTAssertFalse(try item("Etkin").isHidden)
    }
}
