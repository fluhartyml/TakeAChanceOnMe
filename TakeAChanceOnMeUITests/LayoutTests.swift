//
//  LayoutTests.swift
//  TakeAChanceOnMeUITests
//
//  Layout checks from the 2026-12-06 HIG review. Each device bug he reports becomes a check here
//  (his 12-02 rule), so it can't come back unnoticed.
//

import XCTest

final class LayoutTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // REM: His 16e screenshot 2026-12-06: the tab bar covered half of Generate on Take A Chance.
    @MainActor
    func testGenerateClearsTabBarOnTakeAChance() throws {
        let app = XCUIApplication()
        app.launch()
        let tabBar = app.tabBars.firstMatch
        let generate = app.buttons["Generate"].firstMatch
        XCTAssertTrue(generate.waitForExistence(timeout: 5))
        XCTAssertTrue(generate.isHittable, "Generate must be tappable")
        XCTAssertLessThanOrEqual(generate.frame.maxY, tabBar.frame.minY + 1,
                                 "Generate must sit fully above the tab bar")
        attachScreenshot(app, "Take A Chance")
    }

    // REM: His 16e screenshot 2026-12-06: the top die was clipped under the Dice Bag headers.
    @MainActor
    func testDiceBagRowsAllVisible() throws {
        let app = XCUIApplication()
        app.launch()
        app.tabBars.buttons["Dice Bag"].tap()
        let tabBar = app.tabBars.firstMatch
        let header = app.staticTexts["Dice Bag"].firstMatch
        XCTAssertTrue(header.waitForExistence(timeout: 5))

        for n in 1...7 {
            let roll = app.switches["Roll die \(n)"].firstMatch
            XCTAssertTrue(roll.exists, "Die \(n) switch exists")
            XCTAssertTrue(roll.isHittable, "Die \(n) switch is on screen and tappable")
            XCTAssertGreaterThan(roll.frame.minY, header.frame.maxY, "Die \(n) is below the title")
            XCTAssertTrue(app.textFields["Die \(n) maximum"].firstMatch.exists, "Die \(n) box has a spoken name")
        }
        let generate = app.buttons["Generate"].firstMatch
        XCTAssertTrue(generate.isHittable)
        XCTAssertLessThanOrEqual(generate.frame.maxY, tabBar.frame.minY + 1)
        let clear = app.buttons["Clear Results"].firstMatch
        XCTAssertGreaterThanOrEqual(clear.frame.height, 44, "Clear Results is at least 44 pt tall")
        attachScreenshot(app, "Dice Bag")
    }

    private func attachScreenshot(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
