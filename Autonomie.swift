import XCTest

final class Autonomie: XCTestCase {
    func proof(_ name: String, _ app: XCUIApplication) {
        sleep(2)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
        print(name, String(app.debugDescription.prefix(12000)))
    }
    func testBattery() {
        let app = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCUIDevice.shared.press(.home)
        sleep(2)
        app.launchArguments = ["-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR"]
        app.launch()
        proof("reglages", app)
        let battery = app.descendants(matching: .any).matching(NSPredicate(format:"label IN %@", ["Batterie","Battery"])).firstMatch
        for _ in 0..<4 {
            if battery.exists && battery.isHittable { break }
            app.swipeUp()
        }
        guard battery.exists && battery.isHittable else { XCTFail("Batterie absente"); return }
        battery.tap()
        proof("batterie", app)
        let usage = app.descendants(matching: .any).matching(NSPredicate(format:"label CONTAINS[c] 'utilisation de la batterie' OR label CONTAINS[c] 'View All Battery Usage'")).firstMatch
        guard usage.exists && usage.isHittable else { XCTFail("Historique absent"); return }
        usage.tap()
        proof("historique", app)
    }
    func testCalculator() {
        XCUIDevice.shared.press(.home)
        sleep(2)
        let app = XCUIApplication(bundleIdentifier:"com.apple.mobilesafari")
        XCUIDevice.shared.system.open(URL(string:"https://mon.high-phone.info/guides/charge/autonomie-week-end/#calcul")!)
        sleep(4)
        for label in ["Continuer","Continue","Refuser"] {
            let button = app.buttons[label].firstMatch
            if button.exists && button.isHittable { button.tap(); sleep(1) }
        }
        proof("safari", app)
        let field = app.webViews.textFields.firstMatch
        guard field.waitForExistence(timeout:8) else { XCTFail("Champ absent"); return }
        field.tap()
        field.typeText(String(repeating:XCUIKeyboardKey.delete.rawValue,count:3)+"55")
        proof("saisie",app)
        for label in ["OK","Done","Terminé"] {
            let button = app.buttons[label].firstMatch
            if button.exists && button.isHittable { button.tap(); break }
        }
        proof("resultat",app)
        XCTAssertTrue(app.webViews.descendants(matching:.any).matching(NSPredicate(format:"label CONTAINS '30 points à récupérer'")).firstMatch.exists)
    }
}
