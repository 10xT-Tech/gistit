//
//  NoSidewaysScrollUITests.swift
//  EnglishHelper — UITests
//
//  Every screen scrolls up/down only: a sideways drag must not move the page (VerticalScrollView).
//  The drags stay SHORT (~24 pt, slow) — below TabSwipe's commit threshold, so they probe the page
//  without switching tabs (a long swipe now moves to the neighbouring tab by design, TabSwipeUITests);
//  a page wider than the screen would still visibly follow them.
//

import XCTest

final class NoSidewaysScrollUITests: XCTestCase {

    override func setUpWithError() throws { continueAfterFailure = false }

    func testNoScreenDriftsSideways() {
        let app = XCUIApplication()
        app.launchArguments += [
            "-uiTestStubs", "-didCompleteOnboarding", "YES", "-didPrimeMic", "YES",
            "-interfaceLanguage", "en", "-studiedLanguage", "english", "-targetLanguage", "russian",
            "-sayItMode", "howToSay", "-getItMode", "translate", "-seeItMode", "translate",
        ]
        app.launch()

        for tab in ["Say it", "Get it"] {
            app.tab(tab).tap()
            assertStaysPut(app, screen: tab)
        }
        // Settings sheet.
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        assertStaysPut(app, screen: "Settings")
    }

    /// Bottom controls on Online and scrolled results (Explain, Say it) must sit cleanly ABOVE the
    /// floating Liquid Glass tab bar, never tucked underneath it.
    func testBottomControlsClearTheTabBar() {
        let app = XCUIApplication()
        app.launchArguments += [
            "-uiTestStubs", "-didCompleteOnboarding", "YES", "-didPrimeMic", "YES",
            "-interfaceLanguage", "en", "-studiedLanguage", "english", "-targetLanguage", "russian",
            "-sayItMode", "howToSay", "-getItMode", "online", "-seeItMode", "translate",
        ]
        app.launch()

        app.tab("Get it").tap()
        XCTAssertTrue(app.navigationBars["Get it"].waitForExistence(timeout: 5))

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        let getItTab = app.tab("Get it")
        let barTop = min(tabBar.frame.minY, getItTab.frame.minY)
        let window = app.windows.firstMatch
        // Tab bar itself must still sit pinned to the bottom edge of the screen.
        XCTAssertEqual(tabBar.frame.maxY, window.frame.maxY, accuracy: 2,
                       "GlassTabBar drifted off the bottom edge: tabBar=\(tabBar.frame), win=\(window.frame)")

        // 1. Online mode: Listen button must sit completely above the tab bar.
        let listen = app.buttons["Listen"].firstMatch
        XCTAssertTrue(listen.waitForExistence(timeout: 5))
        XCTAssertLessThanOrEqual(
            listen.frame.maxY, barTop - 8,
            "Online Listen button (maxY=\(listen.frame.maxY)) overlaps tabBar (barTop=\(barTop), tabBar=\(tabBar.frame), tabBtn=\(getItTab.frame))"
        )

        // 2. Explain mode result: after scrolling to the bottom, New phrase must sit completely above the tab bar.
        app.buttons["getit.mode.explain"].tap()
        let input = app.textViews["getit.input"].exists ? app.textViews["getit.input"] : app.textFields["getit.input"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.tap()
        input.typeText("break a leg")
        app.buttons["getit.action"].tap()
        let newPhrase = app.buttons["New phrase"].firstMatch
        XCTAssertTrue(newPhrase.waitForExistence(timeout: 10))
        let scroll = app.scrollViews.firstMatch
        for _ in 0..<4 { scroll.swipeUp() }
        XCTAssertLessThanOrEqual(
            newPhrase.frame.maxY, barTop - 8,
            "Explain New phrase button (maxY=\(newPhrase.frame.maxY)) overlaps tabBar (barTop=\(barTop), tabBar=\(tabBar.frame), tabBtn=\(getItTab.frame))"
        )

        // 3. Say it result: after scrolling to the bottom, New phrase must sit completely above the tab bar.
        app.tab("Say it").tap()
        XCTAssertTrue(app.navigationBars["Say it"].waitForExistence(timeout: 5))
        let sayInput = app.textViews["sayit.input"].exists ? app.textViews["sayit.input"] : app.textFields["sayit.input"]
        XCTAssertTrue(sayInput.waitForExistence(timeout: 5))
        sayInput.tap()
        sayInput.typeText("help me")
        app.buttons["sayit.action"].tap()
        let sayNewPhrase = app.buttons["New phrase"].firstMatch
        XCTAssertTrue(sayNewPhrase.waitForExistence(timeout: 10))
        let sayScroll = app.scrollViews.firstMatch
        for _ in 0..<4 { sayScroll.swipeUp() }
        XCTAssertLessThanOrEqual(
            sayNewPhrase.frame.maxY, barTop - 8,
            "Say it New phrase button (maxY=\(sayNewPhrase.frame.maxY)) overlaps tabBar (barTop=\(barTop), tabBar=\(tabBar.frame))"
        )
    }

    /// Drags the page a little left and right and checks its widest visible text didn't move horizontally.
    private func assertStaysPut(_ app: XCUIApplication, screen: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(app.scrollViews.firstMatch.waitForExistence(timeout: 5), "\(screen): no scroll view", file: file, line: line)
        // The one on top: under a sheet (Settings) the screen behind keeps its scroll view too.
        guard let scroll = app.scrollViews.allElementsBoundByIndex.last(where: { $0.isHittable }) else {
            return XCTFail("\(screen): no hittable scroll view", file: file, line: line)
        }
        let probe = scroll.staticTexts.allElementsBoundByIndex.first { $0.isHittable && $0.frame.width > 40 }
            ?? scroll.buttons.allElementsBoundByIndex.first { $0.isHittable }
        guard let probe else { return XCTFail("\(screen): nothing to measure", file: file, line: line) }
        let before = probe.frame.minX
        let start = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.44, dy: 0.5)),
                    withVelocity: .slow, thenHoldForDuration: 0.3)
        let duringLeft = probe.frame.minX
        start.press(forDuration: 0.05, thenDragTo: scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.56, dy: 0.5)),
                    withVelocity: .slow, thenHoldForDuration: 0.3)
        XCTAssertTrue(app.navigationBars[screen].exists, "\(screen): a short drag switched tabs", file: file, line: line)
        XCTAssertEqual(duringLeft, before, accuracy: 1, "\(screen) moved sideways", file: file, line: line)
        XCTAssertEqual(probe.frame.minX, before, accuracy: 1, "\(screen) moved sideways", file: file, line: line)
    }
}
