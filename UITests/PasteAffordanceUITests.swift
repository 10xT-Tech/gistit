//
//  PasteAffordanceUITests.swift
//  EnglishHelper — UITests
//
//  Clipboard monitoring against the REAL system pasteboard, changed from the test-runner process
//  (a different process, like Universal Clipboard or a password manager) while the app is in the
//  foreground — the case iOS never announces with UIPasteboard.changedNotification.
//   • On Get it: Explain/Translate (`getit.action`) is ALWAYS visible and disabled while the field
//     is empty; Paste (`getit.paste`) is a dedicated button below it — enabled when the clipboard
//     has plain text, disabled when empty or rich-text-only.
//   • On Say it: `sayit.action` shares the single slot (Paste when empty + clipboard text, else
//     the mode action).
//   • `-uiTestPasteControlUnavailable` simulates iOS failing to draw `UIPasteControl` and verifies
//     the app's own fallback Paste button renders and fills the field.
//

import XCTest

final class PasteAffordanceUITests: XCTestCase {

    override func setUpWithError() throws { continueAfterFailure = false }

    private func launchGetIt(_ extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += extra + [
            "-uiTestStubs", "-didCompleteOnboarding", "YES", "-didPrimeMic", "YES",
            "-interfaceLanguage", "en", "-studiedLanguage", "english", "-targetLanguage", "russian",
            "-toneOfVoice", "casual", "-sayItMode", "howToSay", "-getItMode", "explain",
        ]
        app.launch()
        app.tab("Get it").tap()
        XCTAssertTrue(app.navigationBars["Get it"].waitForExistence(timeout: 5))
        return app
    }

    /// Text cleared from the clipboard by another process while on screen: the dedicated Paste button
    /// disables while the Explain button stays visible and disabled.
    func testExternalClipboardClearDisablesPasteButton() {
        UIPasteboard.general.string = "hello"
        let app = launchGetIt()
        let action = app.buttons["getit.action"]
        let paste = app.buttons["getit.paste"]
        XCTAssertTrue(action.waitForExistence(timeout: 3))
        XCTAssertEqual(action.label, "Explain")
        XCTAssertFalse(action.isEnabled)
        XCTAssertTrue(paste.waitForExistence(timeout: 3))
        XCTAssertTrue(paste.isEnabled)

        UIPasteboard.general.items = []
        let disabled = expectation(for: NSPredicate(format: "enabled == NO"), evaluatedWith: paste)
        wait(for: [disabled], timeout: 5)
        XCTAssertEqual(action.label, "Explain")
        XCTAssertFalse(action.isEnabled)
    }

    /// Text copied by another process while on screen: the Paste button enables automatically.
    func testExternalCopyEnablesPasteButton() {
        UIPasteboard.general.items = []
        let app = launchGetIt()
        let paste = app.buttons["getit.paste"]
        XCTAssertTrue(paste.waitForExistence(timeout: 3))
        XCTAssertFalse(paste.isEnabled)

        UIPasteboard.general.string = "arrived later"
        let enabled = expectation(for: NSPredicate(format: "enabled == YES"), evaluatedWith: paste)
        wait(for: [enabled], timeout: 5)
    }

    /// Clipboard content the system control refuses (rich text with no plain-text form) must keep
    /// Paste disabled.
    func testRichTextWithoutPlainTextKeepsPasteDisabled() {
        UIPasteboard.general.setItems([["public.rtf": Data("{\\rtf1\\ansi hello}".utf8)]])
        let app = launchGetIt()
        let paste = app.buttons["getit.paste"]
        XCTAssertTrue(paste.waitForExistence(timeout: 3))
        Thread.sleep(forTimeInterval: 1.5)   // past the first clipboard looks
        XCTAssertFalse(paste.isEnabled)
    }

    /// iOS can't draw its paste control: the app's own Paste button stands in, reads the clipboard
    /// (iOS asks to allow it), fills the field, and immediately starts the request.
    func testTheAppsOwnPasteButtonStandsInForTheSystemControl() {
        UIPasteboard.general.string = "break a leg"
        let app = launchGetIt(["-uiTestPasteControlUnavailable"])
        let action = app.buttons["getit.action"]
        let paste = app.buttons["getit.paste"]
        XCTAssertTrue(paste.waitForExistence(timeout: 3))
        XCTAssertEqual(paste.label, "Paste")
        XCTAssertTrue(paste.isEnabled)
        XCTAssertTrue(drawsSomething(paste), "the Paste button is empty")
        paste.tap()

        if allowPaste(app) {
            let field = app.descendants(matching: .any).matching(identifier: "getit.input").firstMatch
            let filled = expectation(for: NSPredicate(format: "value == %@", "break a leg"), evaluatedWith: field)
            wait(for: [filled], timeout: 5)
            // Auto-submitted: once the stubbed explanation lands, "New phrase" appears and Explain is enabled.
            XCTAssertTrue(app.buttons["New phrase"].waitForExistence(timeout: 10))
            XCTAssertEqual(action.label, "Explain")
            XCTAssertTrue(action.isEnabled)
        } else {
            let disabled = expectation(for: NSPredicate(format: "enabled == NO"), evaluatedWith: paste)
            wait(for: [disabled], timeout: 5)
            Thread.sleep(forTimeInterval: 2.2)   // past the next looks at the clipboard
            XCTAssertFalse(paste.isEnabled)
            XCTAssertFalse(action.isEnabled)
        }
    }

    /// Say it keeps its shared action/Paste slot unchanged.
    func testTheAppsOwnPasteButtonOnSayIt() {
        UIPasteboard.general.string = "how do I thank them"
        let app = XCUIApplication()
        app.launchArguments += [
            "-uiTestPasteControlUnavailable",
            "-uiTestStubs", "-didCompleteOnboarding", "YES", "-didPrimeMic", "YES",
            "-interfaceLanguage", "en", "-studiedLanguage", "english", "-targetLanguage", "russian",
            "-toneOfVoice", "casual", "-sayItMode", "howToSay", "-getItMode", "explain",
        ]
        app.launch()
        app.tab("Say it").tap()
        let action = app.buttons["sayit.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        XCTAssertEqual(action.label, "Paste")
        XCTAssertTrue(drawsSomething(action), "the Paste slot is empty")
        action.tap()

        if allowPaste(app) {
            let changed = expectation(for: NSPredicate(format: "label != %@ AND enabled == YES", "Paste"), evaluatedWith: action)
            wait(for: [changed], timeout: 5)
        } else {
            expectRefusedPasteLeavesTheModeButton(action)
        }
    }

    private func allowPaste(_ app: XCUIApplication) -> Bool {
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Allow Paste"]
        guard allow.waitForExistence(timeout: 3) else { return false }
        allow.tap()
        return true
    }

    private func expectRefusedPasteLeavesTheModeButton(_ action: XCUIElement) {
        let back = expectation(for: NSPredicate(format: "label != %@ AND enabled == NO", "Paste"), evaluatedWith: action)
        wait(for: [back], timeout: 5)
        Thread.sleep(forTimeInterval: 2.2)   // past the next looks at the clipboard
        XCTAssertNotEqual(action.label, "Paste")
        XCTAssertFalse(action.isEnabled)
    }

    private func drawsSomething(_ element: XCUIElement) -> Bool {
        let shot = XCUIScreen.main.screenshot().image
        let scale = shot.scale, frame = element.frame
        let rect = CGRect(x: frame.minX * scale, y: frame.minY * scale, width: frame.width * scale, height: frame.height * scale)
        guard let crop = shot.cgImage?.cropping(to: rect) else { return false }
        let width = crop.width, height = crop.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        context.draw(crop, in: CGRect(x: 0, y: 0, width: width, height: height))
        var darkest = 255, lightest = 0
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let value = (Int(pixels[i]) + Int(pixels[i + 1]) + Int(pixels[i + 2])) / 3
            darkest = min(darkest, value); lightest = max(lightest, value)
        }
        return lightest - darkest > 40
    }
}
