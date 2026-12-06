//
//  LayoutTests.swift
//  TakeAChanceOnMeUITests
//
//  Each device bug he reports becomes a check here (his 12-02 rule), so it can't come back
//  unnoticed. Controls are found by identifier, so changing a word on screen doesn't break a test.
//

import XCTest

@MainActor
final class LayoutTests: XCTestCase {

    override func setUp() async throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    /// Starts as a fresh install would: the launch arguments outrank anything saved earlier.
    private func launch(size: String = "L", fresh: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategory\(size)"]
        if fresh { app.launchArguments += ["-dice", "none", "-chanceMaximum", "<integer>100</integer>"] }
        app.launch()
        return app
    }

    private func element(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func open(_ tab: String, in app: XCUIApplication) {
        let button = app.buttons[tab].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 10), tab)
        button.tap()
    }

    private func shoot(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    // REM: His iPhone, build 15, 2026-12-06 10:21: the tab bar covered half of Generate.
    func testGenerateIsNeverUnderTheTabBar() {
        for size in ["L", "XXXL", "AccessibilityL", "AccessibilityXXXL"] {
            let app = launch(size: size)
            let isPhone = app.tabBars.firstMatch.waitForExistence(timeout: 5) && app.tabBars.firstMatch.frame.minY > app.frame.midY
            for (tab, id) in [("Take A Chance", "chance.generate"), ("Dice Bag", "dice.generate")] {
                open(tab, in: app)
                let generate = element(app, id)
                XCTAssertTrue(generate.waitForExistence(timeout: 5))
                shoot(app, "\(tab) \(size)")
                XCTAssertTrue(generate.isHittable, "\(tab) at \(size)")
                if isPhone {
                    XCTAssertLessThanOrEqual(generate.frame.maxY, app.tabBars.firstMatch.frame.minY + 1, "\(tab) at \(size)")
                }
                // REM: He asked for no scrolling (2026-12-06 11:04), at the large text he uses.
                if size != "AccessibilityXXXL" {
                    let last = element(app, tab == "Dice Bag" ? "dice.row.7.on" : "chance.max")
                    XCTAssertLessThanOrEqual(last.frame.maxY, generate.frame.minY, "Fits: \(tab) at \(size)")
                    // REM: His word 2026-12-06: the title and die go below the 100 and above Generate.
                    if tab == "Take A Chance" {
                        let title = element(app, "chance.title"), tagline = element(app, "chance.tagline")
                        XCTAssertTrue(title.exists, "Title at \(size)")
                        XCTAssertGreaterThanOrEqual(title.frame.minY, last.frame.maxY, "Title below the number at \(size)")
                        let bottom = tagline.exists ? tagline : title
                        XCTAssertLessThanOrEqual(bottom.frame.maxY, generate.frame.minY, "Title above Generate at \(size)")
                    }
                }
            }
            open("About", in: app)
            let feedback = element(app, "about.feedback")
            XCTAssertTrue(feedback.waitForExistence(timeout: 5))
            shoot(app, "About \(size)")
            XCTAssertTrue(feedback.isHittable, "Send Feedback at \(size)")
            // REM: His word 2026-12-06: "you shouldnt really need to scroll in take a chance on me".
            if size != "AccessibilityXXXL" {
                let credits = element(app, "about.credits")
                XCTAssertTrue(credits.isHittable, "All of About fits at \(size)")
                if isPhone { XCTAssertLessThanOrEqual(credits.frame.maxY, app.tabBars.firstMatch.frame.minY, "About at \(size)") }
            }
            app.terminate()
        }
    }

    // REM: Build 22 on his phone, 2026-12-06 14:03: the box read "1..." instead of "100". Bold is
    // the widest the digits get (the Bold Text setting).
    func testNumbersAreNeverCutOff() {
        for size in ["L", "XL", "XXL", "XXXL", "AccessibilityM", "AccessibilityL", "AccessibilityXXXL"] {
            let app = launch(size: size)
            let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(rawValue: "UICTContentSizeCategory\(size)"))
            let body = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits)
            let digits = ("100" as NSString).size(withAttributes: [.font: UIFont.boldSystemFont(ofSize: body.pointSize)]).width
            let box = element(app, "chance.max")
            XCTAssertTrue(box.waitForExistence(timeout: 10))
            shoot(app, "Width Chance \(size)")
            XCTAssertGreaterThanOrEqual(box.frame.width, digits + 14, "Take A Chance box at \(size)")
            open("Dice Bag", in: app)
            let sides = element(app, "dice.row.1.sides"), toggle = element(app, "dice.row.1.on")
            XCTAssertTrue(sides.waitForExistence(timeout: 5))
            shoot(app, "Width Dice \(size)")
            XCTAssertGreaterThanOrEqual(sides.frame.width, digits + 14, "Dice box at \(size)")
            // On one line, the result sits between the switch and the box.
            if toggle.frame.maxY > sides.frame.midY {
                let room = sides.frame.minX - toggle.frame.maxX
                print("WIDTH \(size) digits \(Int(digits)) box \(Int(sides.frame.width)) room for result \(Int(room))")
                XCTAssertGreaterThanOrEqual(room, digits + 16, "Dice result at \(size)")
            }
            app.terminate()
        }
    }

    func testNumberBoxRules() {
        let app = launch()
        let box = element(app, "chance.max"), generate = element(app, "chance.generate")
        XCTAssertTrue(box.waitForExistence(timeout: 10))
        box.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        shoot(app, "Keyboard")
        XCTAssertTrue(generate.isHittable)
        XCTAssertFalse(element(app, "chance.done").frame.intersects(generate.frame), "Done does not cover Generate")

        // REM: One delete clears it, because tapping the box selects the whole number.
        box.typeText(XCUIKeyboardKey.delete.rawValue)
        XCTAssertTrue(element(app, "chance.error").waitForExistence(timeout: 3), "An empty box asks for a number")
        XCTAssertFalse(generate.isEnabled)
        shoot(app, "Empty")
        box.typeText("0")
        XCTAssertFalse(generate.isEnabled, "0 is not allowed")
        box.typeText(XCUIKeyboardKey.delete.rawValue + "500")
        XCTAssertEqual(box.value as? String, "100")
        box.typeText("7")
        XCTAssertEqual(box.value as? String, "100", "Typing past 100 stays at 100")
        box.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 4) + "1")
        generate.tap()
        XCTAssertEqual(element(app, "chance.result").value as? String, "1")
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 5), "Generate closes the number pad")
        shoot(app, "Result")

        // REM: Build 23 opened with his last roll "where the ? used to be" (2026-12-06).
        app.terminate()
        let again = launch(fresh: false)
        XCTAssertTrue(element(again, "chance.result").waitForExistence(timeout: 10))
        XCTAssertEqual(element(again, "chance.result").value as? String, "No result yet", "Opens with ?")
    }

    func testFreshDiceBagRollsAndRemembers() {
        var app = launch()
        open("Dice Bag", in: app)
        XCTAssertFalse(element(app, "dice.clear").isEnabled, "Nothing to clear yet")
        app.switches["dice.row.3.on"].switches.firstMatch.tap()
        element(app, "dice.row.2.sides").tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        element(app, "dice.row.2.sides").typeText("4")
        XCTAssertEqual(element(app, "dice.row.2.sides").value as? String, "4", "A new digit replaces the old number")
        element(app, "dice.generate").tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 5), "Generate closes the number pad")
        for n in 1...7 {
            let value = element(app, "dice.row.\(n).result").value as? String ?? ""
            if n == 3 {
                XCTAssertEqual(value, "No result", "A die that is off is skipped")
            } else {
                XCTAssertTrue((1...6).contains(Int(value) ?? 0), "Die \(n) rolled \(value)")
            }
        }
        shoot(app, "Rolled")
        let first = element(app, "dice.row.1.result").value as? String
        app.terminate()

        app = launch(fresh: false)
        open("Dice Bag", in: app)
        XCTAssertEqual(element(app, "dice.row.1.result").value as? String, first, "Results survive closing the app")
        XCTAssertEqual(app.switches["dice.row.3.on"].value as? String, "0", "So do the switches")
        element(app, "dice.clear").tap()
        XCTAssertEqual(element(app, "dice.row.1.result").value as? String, "No result")
    }

    func testFeedback() {
        let app = launch()
        open("About", in: app)
        element(app, "about.feedback").tap()
        let compose = element(app, "feedback.compose"), text = element(app, "feedback.text")
        XCTAssertTrue(text.waitForExistence(timeout: 5))
        XCTAssertFalse(compose.isEnabled, "Nothing written yet")
        shoot(app, "Feedback")

        text.tap()
        text.typeText("Test")
        XCTAssertTrue(compose.isEnabled)
        // Text in the form also keeps a swipe from closing it.
        if !element(app, "feedback.attach").isHittable { app.swipeUp() }
        element(app, "feedback.attach").tap()
        let photo = app.images.matching(NSPredicate(format: "label BEGINSWITH 'Photo,'")).firstMatch
        XCTAssertTrue(photo.waitForExistence(timeout: 20), "The photo picker opens")
        photo.tap()
        let remove = element(app, "feedback.remove")
        XCTAssertTrue(remove.waitForExistence(timeout: 20), "The picture is attached")
        _ = app.keyboards.firstMatch.waitForNonExistence(timeout: 5)
        shoot(app, "Attached")
        XCTAssertTrue(remove.isHittable, "Remove needs no scrolling")
        remove.tap()
        XCTAssertTrue(remove.waitForNonExistence(timeout: 5), "The picture is removed")

        element(app, "feedback.cancel").tap()
        let discard = app.buttons["Discard Feedback"].firstMatch
        XCTAssertTrue(discard.waitForExistence(timeout: 5), "Cancel asks before throwing text away")
        shoot(app, "Discard")
        discard.tap()
        XCTAssertTrue(text.waitForNonExistence(timeout: 5))
    }

    func testSideways() {
        let app = launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        for (tab, id) in [("Take A Chance", "chance.generate"), ("Dice Bag", "dice.generate"), ("About", "about.feedback")] {
            open(tab, in: app)
            let main = element(app, id)
            XCTAssertTrue(main.waitForExistence(timeout: 5))
            shoot(app, "\(tab) sideways")
            if tab == "About", !main.isHittable { app.swipeUp() }
            XCTAssertTrue(main.isHittable, "\(tab) sideways")
        }
        XCUIDevice.shared.orientation = .portrait
    }

    /// Apple's own check for contrast, spoken names, traits and tap sizes. Clipping and text size
    /// are covered by the screens at four sizes above.
    func testAppleAccessibilityAudit() throws {
        continueAfterFailure = true
        let app = launch()
        for tab in ["Take A Chance", "Dice Bag", "About"] {
            open(tab, in: app)
            try audit(app, tab)
        }
        element(app, "about.feedback").tap()
        XCTAssertTrue(element(app, "feedback.text").waitForExistence(timeout: 5))
        try audit(app, "Send Feedback")
    }

    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.performAccessibilityAudit(for: [.contrast, .sufficientElementDescription, .trait, .hitRegion]) { issue in
            let element = issue.element
            // Left to Apple: its toolbar buttons, its gray footer text ("nearly passed"), and
            // controls that are turned off.
            let isApples = element == nil || element?.isEnabled == false
                || issue.compactDescription.contains("nearly")
                || ["feedback.cancel", "dice.clear"].contains(element?.identifier ?? "")
            print("AUDIT \(screen) \(isApples ? "skipped" : "FAILED"): \(issue.compactDescription) | \(element?.identifier ?? "-") \(element?.label ?? "-")")
            return isApples
        }
    }
}
