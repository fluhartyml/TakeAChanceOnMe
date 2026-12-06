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
        let header = app.navigationBars["Dice Bag"].firstMatch
        XCTAssertTrue(header.waitForExistence(timeout: 5))

        for n in 1...7 {
            let roll = app.switches["Roll die \(n)"].firstMatch
            XCTAssertTrue(roll.exists, "Die \(n) switch exists")
            // REM: A 16e shows all seven at once. On a shorter iPhone (SE) the list scrolls.
            if !roll.isHittable && app.frame.height < 800 { app.swipeUp() }
            XCTAssertTrue(roll.isHittable, "Die \(n) switch is on screen and tappable")
            XCTAssertGreaterThan(roll.frame.minY, header.frame.maxY, "Die \(n) is below the title")
            XCTAssertTrue(app.textFields["Die \(n) maximum"].firstMatch.exists, "Die \(n) box has a spoken name")
        }
        let generate = app.buttons["Generate"].firstMatch
        XCTAssertTrue(generate.isHittable)
        XCTAssertLessThanOrEqual(generate.frame.maxY, tabBar.frame.minY + 1)
        XCTAssertTrue(app.buttons["Clear Results"].firstMatch.isHittable)
        attachScreenshot(app, "Dice Bag")
    }

    // REM: His iPhone, build 15, 2026-12-06 10:21: Generate was under the tab bar again. The first
    // check only ran at the default text size. At 10:23 he found the same bug on About. This one
    // walks the larger sizes on all three tabs, and checks that the main button is fully above
    // the tab bar before anyone scrolls.
    @MainActor
    func testMainButtonClearsTabBarAtEveryTextSize() throws {
        for size in ["L", "XL", "XXL", "XXXL", "AccessibilityM", "AccessibilityXXXL"] {
            let app = XCUIApplication()
            app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategory\(size)"]
            app.launch()
            let tabBar = app.tabBars.firstMatch
            for (tab, button) in [("Take A Chance", "Generate"), ("Dice Bag", "Generate"), ("About", "Send Feedback")] {
                app.tabBars.buttons[tab].tap()
                let main = app.buttons[button].firstMatch
                XCTAssertTrue(main.waitForExistence(timeout: 5), "\(tab) at \(size)")
                attachScreenshot(app, "\(tab) \(size)")
                XCTAssertTrue(main.isHittable, "\(button) is tappable: \(tab) at \(size)")
                XCTAssertLessThanOrEqual(main.frame.maxY, tabBar.frame.minY + 1,
                                         "\(button) is above the tab bar: \(tab) at \(size)")
            }
            app.terminate()
        }
    }

    // REM: Generate has to stay reachable while the number pad is up, and give a result.
    @MainActor
    func testGenerateWithKeyboardUp() throws {
        let app = XCUIApplication()
        app.launch()
        let box = app.textFields.firstMatch
        XCTAssertTrue(box.waitForExistence(timeout: 5))
        box.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(app, "Keyboard")
        let generate = app.buttons["Generate"].firstMatch
        XCTAssertTrue(generate.isHittable, "Generate is tappable with the number pad up")
        let done = app.buttons["Done"].firstMatch
        XCTAssertTrue(done.exists, "Done closes the number pad")
        XCTAssertFalse(done.frame.intersects(generate.frame), "Done does not cover Generate")
        generate.tap()
        let result = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Result '")).firstMatch
        XCTAssertTrue(result.waitForExistence(timeout: 5), "Generate shows a result")
        attachScreenshot(app, "Result")
        XCTAssertTrue(app.tabBars.buttons["About"].waitForExistence(timeout: 5))
        app.tabBars.buttons["About"].tap()
        app.buttons["Send Feedback"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Cancel"].firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(app, "Feedback")
    }

    private func attachScreenshot(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
