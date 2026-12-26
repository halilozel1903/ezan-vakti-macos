import XCTest

/// Opens the app like a new user, chooses a place and reads the live times.
@MainActor
final class EzanVaktiUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testChoosesAPlaceAndShowsTheTimes() throws {
        launch(language: "tr")
        let window = app.windows["Konum seçimi"]
        XCTAssertTrue(window.waitForExistence(timeout: 20), app.debugDescription)
        sleep(5)
        try save(window, "place")

        // A province outside Istanbul, typed without the Turkish letters.
        window.textFields.firstMatch.click()
        window.textFields.firstMatch.typeText("esk")
        window.buttons["Eskişehir"].click()
        XCTAssertTrue(window.waitForNonExistence(timeout: 60), app.debugDescription)

        openPanel()
        XCTAssertTrue(app.staticTexts["SIRADAKİ VAKİT"].waitForExistence(timeout: 20), app.debugDescription)
        for prayer in ["İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı"] {
            XCTAssertTrue(app.staticTexts[prayer].firstMatch.exists, "\(prayer) is missing")
        }
        try save(panel, "panel-tr")

        launch(language: "en")
        openPanel()
        XCTAssertTrue(app.staticTexts["NEXT PRAYER"].waitForExistence(timeout: 20), app.debugDescription)
        XCTAssertTrue(app.staticTexts["Maghrib"].firstMatch.exists)
        try save(panel, "panel-en")
    }

    private var panel: XCUIElement {
        app.dialogs.firstMatch.exists ? app.dialogs.firstMatch : app.windows.firstMatch
    }

    private func launch(language: String) {
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-ShowInDock", "YES"]
        app.launch()
    }

    private func openPanel() {
        let item = app.statusItems.firstMatch
        XCTAssertTrue(item.waitForExistence(timeout: 20), app.debugDescription)
        item.click()
        sleep(3)
    }

    private func save(_ element: XCUIElement, _ name: String) throws {
        let attachment = XCTAttachment(screenshot: element.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
