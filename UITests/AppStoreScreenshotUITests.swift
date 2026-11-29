//
//  AppStoreScreenshotUITests.swift
//  EnglishHelper — UITests
//
//  The App Store screens, studied French / native English. `testUnderstandScreens`: Say it and Get it
//  with REAL answers from Claude (`-screenshotLiveLLM`, the development key — needs the network), a
//  photo loaded by `-screenshotPhoto` (SCREENSHOT_PHOTO in the test environment, made by
//  tools/appstore/notice.swift) and a scripted Online session. `testStudyScreens`: the believable French
//  deck (`-screenshotDeck`): the dashboard, a flashcard (question and answer), In flashcards and Caught.
//  tools/appstore/make.sh runs both and frames the shots for the store. Kept as screenshot
//  attachments — run on the 6.9" and 6.3" simulators with the status bar overridden (09:41, full
//  battery), export with xcresulttool. Not part of the regular suite's assertions beyond reaching
//  each screen.
//

import XCTest

final class AppStoreScreenshotUITests: XCTestCase {

    override func setUpWithError() throws { continueAfterFailure = false }

    private func launch(sayItMode: String = "howToSay", getItMode: String = "explain",
                        extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += [
            "-uiTestStubs", "-screenshotDeck", "-screenshotLiveLLM",
            "-didCompleteOnboarding", "YES", "-didPrimeMic", "YES",
            "-interfaceLanguage", "en", "-studiedLanguage", "french", "-targetLanguage", "english",
            "-AppleLanguages", "(en-GB)", "-AppleLocale", "en_GB",
            "-sayItMode", sayItMode, "-getItMode", getItMode, "-toneOfVoice", "casual",
        ] + extra
        app.launch()
        return app
    }

    private func field(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        let tf = app.textFields[id]
        return tf.exists ? tf : app.textViews[id]
    }

    /// Type, send, and wait for the model's answer (a real request: it takes a while).
    private func ask(_ app: XCUIApplication, input: String, text: String, action: String, wait: UInt32 = 30) {
        let box = field(app, input)
        XCTAssertTrue(box.waitForExistence(timeout: 10))
        box.tap()
        box.typeText(text)
        app.buttons[action].tap()
        sleep(wait)
    }

    func testUnderstandScreens() throws {
        var app = launch()
        app.tab("Say it").tap()
        ask(app, input: "sayit.input", text: "Could I swap this for a bigger size?", action: "sayit.action")
        shoot("01-sayit-howtosay")

        app.tab("Get it").tap()
        ask(app, input: "getit.input", text: "ça ne casse pas trois pattes à un canard", action: "getit.action")
        shoot("03-getit-explain")

        app.buttons["getit.mode.online"].tap()
        let listen = app.buttons["Listen"]
        XCTAssertTrue(listen.waitForExistence(timeout: 5))
        listen.tap()
        sleep(3)
        shoot("05-getit-online")

        // Each of the rest on a fresh launch: an empty field, the mode set from the start.
        app.terminate()
        app = launch(sayItMode: "whatToSay")
        app.tab("Say it").tap()
        ask(app, input: "sayit.input", text: "At the bakery: two croissants and a baguette, please",
            action: "sayit.action")
        shoot("02-sayit-whattosay")

        // The photo, translated: a fresh launch with the photo picked.
        let photo = ProcessInfo.processInfo.environment["SCREENSHOT_PHOTO"] ?? ""
        XCTAssertFalse(photo.isEmpty, "set SCREENSHOT_PHOTO to the notice photo")
        app.terminate()
        app = launch(getItMode: "translate", extra: ["-screenshotPhoto", photo])
        app.tab("Get it").tap()
        sleep(40)
        // Scroll so the photo's lower half and the first translations share the screen.
        let window = app.windows.firstMatch
        window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.70))
            .press(forDuration: 0.1, thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55)))
        sleep(2)
        shoot("04-getit-photo")
    }

    func testStudyScreens() throws {
        let app = XCUIApplication()
        app.launchArguments += [
            "-uiTestStubs", "-screenshotDeck", "-didCompleteOnboarding", "YES", "-didPrimeMic", "YES",
            "-interfaceLanguage", "en", "-studiedLanguage", "french", "-targetLanguage", "english",
            "-AppleLanguages", "(en-GB)", "-AppleLocale", "en_GB",
        ]
        app.launch()
        app.tab("Study").tap()
        let start = app.buttons["flashcards.start"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        sleep(2)
        shoot("07-study-dashboard")

        start.tap()
        let reveal = app.buttons["flashcards.reveal"]
        XCTAssertTrue(reveal.waitForExistence(timeout: 5))
        sleep(1)
        shoot("08-flashcard-question")
        reveal.tap()
        sleep(1)
        shoot("09-flashcard-answer")
        app.buttons["flashcards.close"].firstMatch.tap()

        let studying = app.buttons["study.studying"]
        XCTAssertTrue(studying.waitForExistence(timeout: 5))
        studying.tap()
        sleep(2)
        shoot("10-in-flashcards")
        app.navigationBars.firstMatch.buttons.element(boundBy: 0).tap()

        let caught = app.buttons["study.caught"]
        XCTAssertTrue(caught.waitForExistence(timeout: 5))
        caught.tap()
        sleep(2)
        shoot("11-caught")
    }

    private func shoot(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
