import XCTest

/// Walks through the app and saves screenshots as test attachments.
/// CI exports them so the widgets can be checked visually without a Mac.
///
/// The gallery's theme and size are set with launch arguments instead of taps,
/// so nothing depends on scrolling a chip into view.
final class GalleryScreenshotTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = true
    }

    /// (theme, size, extra screens to scroll)
    private let galleryShots: [(String, String, Int)] = [
        ("sunset", "small", 3),
        ("sunset", "medium", 6),
        ("sunset", "large", 8),
        ("midnight", "small", 3),
        ("pastel", "medium", 3),
        ("paper", "small", 3),
        ("neon", "medium", 3),
        ("aurora", "large", 3),
        ("cosmic", "small", 3),
    ]

    func testCaptureGallery() {
        let app = XCUIApplication()
        for (index, shot) in galleryShots.enumerated() {
            let (theme, size, scrolls) = shot
            app.launchArguments = ["-galleryTheme", theme, "-gallerySize", size]
            app.launch()
            _ = app.navigationBars.firstMatch.waitForExistence(timeout: 10)
            let prefix = String(format: "%02d-%@-%@", index + 1, theme, size)
            snap(app, "\(prefix)-0")
            for page in 0..<scrolls {
                app.swipeUp()
                snap(app, "\(prefix)-\(page + 1)")
            }
        }
    }

    func testCaptureOtherScreens() {
        let app = XCUIApplication()
        app.launch()

        app.tabBars.buttons["Themes"].tap()
        snap(app, "50-themes")
        app.swipeUp()
        snap(app, "51-themes-more")
        app.swipeDown()

        let card = app.buttons["theme-card-sunset"]
        if card.waitForExistence(timeout: 5) {
            card.tap()
            snap(app, "52-editor")
            app.swipeUp()
            snap(app, "53-editor-controls")
            app.swipeUp()
            snap(app, "54-editor-controls-more")
            if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
        }

        app.tabBars.buttons["Content"].tap()
        snap(app, "60-content")
        app.tabBars.buttons["Settings"].tap()
        snap(app, "70-settings")
    }

    private func snap(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
