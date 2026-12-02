import XCTest

/// `NavigationAction.menuProvider`：按钮由系统 item 承载，轻点直接展开系统菜单。
final class NavigationMenuProviderUITests: XCTestCase {
    @MainActor
    func testMenuActionPresentsSystemMenuFromBarButton() throws {
        guard #available(iOS 16.0, *) else { throw XCTSkip("UIBarButtonItem.menu requires iOS 16") }
        let app = XCUIApplication()
        app.launchArguments = ["-open-navbutton-demo", "-navbutton", "-navbutton-effect", "glass", "-system-bars"]
        app.launch()
        XCTAssertTrue(app.staticTexts["nav.status"].waitForExistence(timeout: 10))

        let more = app.buttons["action.nav.menu"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout: 5), "菜单动作应出现在导航栏")
        XCTAssertTrue(more.isHittable)
        XCTAssertEqual(more.label, "更多")

        // 点击前记录栏上元素数量；系统菜单展开后会多出一个菜单容器。
        let before = app.descendants(matching: .any).count
        more.tap()
        let appeared = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in app.descendants(matching: .any).count > before }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [appeared], timeout: 5), .completed, "点击后应展开系统菜单")

        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "navigation-menu-provider-open"
        shot.lifetime = .keepAlways
        add(shot)
    }
}
