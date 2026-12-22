import XCTest

/// Walks through the app and saves screenshots as test attachments.
/// CI exports them so the widgets can be checked visually without a Mac.
final class GalleryScreenshotTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = true
    }

    func testCaptureGalleryAndEditor() {
        let app = XCUIApplication()
        app.launch()

        // Gallery with the default theme, scrolled through every widget.
        snap(app, "01-gallery-top")
        for i in 2...7 {
            app.swipeUp()
            snap(app, String(format: "%02d-gallery-scroll", i))
        }

        // Same gallery in a few other themes.
        for (n, themeID) in ["midnight", "pastel", "paper", "neon"].enumerated() {
            for _ in 0..<8 { app.swipeDown() }
            let chip = app.buttons["theme-chip-\(themeID)"]
            if chip.waitForExistence(timeout: 3) {
                var attempts = 0
                while !chip.isHittable && attempts < 4 {
                    // Scroll the chip row (not the page) by swiping on a visible chip.
                    let chips = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'theme-chip-'"))
                    chips.allElementsBoundByIndex.first(where: { $0.isHittable })?.swipeLeft()
                    attempts += 1
                }
                if chip.isHittable { chip.tap() }
            }
            snap(app, String(format: "1%d-theme-%@-top", n, themeID))
            app.swipeUp()
            app.swipeUp()
            snap(app, String(format: "1%d-theme-%@-scroll", n, themeID))
        }

        // Themes tab and the editor.
        app.tabBars.buttons["Themes"].tap()
        snap(app, "20-themes")
        let card = app.buttons["theme-card-aurora"]
        if card.waitForExistence(timeout: 3) {
            card.tap()
            snap(app, "21-editor")
            app.swipeUp()
            snap(app, "22-editor-controls")
            app.buttons["Cancel"].tap()
        }

        app.tabBars.buttons["Content"].tap()
        snap(app, "30-content")
        app.tabBars.buttons["Settings"].tap()
        snap(app, "40-settings")
    }

    private func snap(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
