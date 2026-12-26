@testable import LoomDesktop
@testable import LoomRenderer
import LoomCompiler
import LoomCore
import LoomNavigation
import XCTest

final class EditMenuMotionTests: XCTestCase {
    private let size = CGSize(width: 400, height: 300)

    private func open(at point: CGPoint) throws -> Screen {
        let screen = try Screen(document: LoomCompiler.compile("TextField(\"Name\").frame(width: 400, height: 300)"), title: "", size: size, state: [:])
        screen.frame(size, scale: 1, time: 0)
        screen.click(point, button: 1)
        screen.frame(size, scale: 1, time: 1)
        return screen
    }

    func testLeavingTheWindowClosesTheMenusOfFieldsAndText() throws {
        let active = Screen.isWindowActive
        defer { Screen.isWindowActive = active }
        var isActive = true
        Screen.isWindowActive = { isActive }
        let field = try open(at: CGPoint(x: 50, y: 40)), window = try Screen(document: LoomCompiler.compile("Media(\"screen:child\").frame(width: 400, height: 300)"), title: "", size: size, state: [:])
        let child = try Screen(document: LoomCompiler.compile("TextField(\"Name\").frame(width: 400, height: 300)"), title: "", size: size, state: [:])
        window.embedded = { $0 == "screen:child" ? child : nil }
        window.frame(size, scale: 1, time: 0)
        window.click(CGPoint(x: 50, y: 40), button: 1)
        window.frame(size, scale: 1, time: 1)
        XCTAssertNotNil(field.openMenu)
        XCTAssertNotNil(child.openMenu)
        isActive = false
        for screen in [field, window] { screen.frame(size, scale: 1, time: 2) }
        XCTAssertNil(field.openMenu)
        XCTAssertNil(child.openMenu)
        isActive = true
        for screen in [field, window] { screen.frame(size, scale: 1, time: 3) }
        XCTAssertNil(field.openMenu)
        XCTAssertNil(child.openMenu)
    }

    func testAMenuThatNoLongerFitsTheWindowCloses() throws {
        let screen = try open(at: CGPoint(x: 200, y: 40))
        screen.makeWay()
        try host(screen, size)
        screen.click(CGPoint(x: 200, y: 40), button: 1)
        let edge = try XCTUnwrap(screen.menuFrame).maxX
        frame(Float(edge) - 1, 300, 1, LoomHostMotion.now())
        XCTAssertNil(screen.openMenu)
    }
}
