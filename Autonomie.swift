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
    func testCalculator() {
        XCUIDevice.shared.press(.home)
        sleep(2)
        let app = XCUIApplication(bundleIdentifier:"com.apple.mobilesafari")
        XCUIDevice.shared.system.open(URL(string:"https://mon.high-phone.info/guides/charge/autonomie-week-end/#calcul")!)
        let field = app.textFields.matching(NSPredicate(format:"label BEGINSWITH 'Consommation par jour'")).firstMatch
        guard field.waitForExistence(timeout:60) else { proof("absent",app); XCTFail(); return }
        sleep(4)
        XCUIDevice.shared.press(.home)
        proof("accueil",app)
        app.activate()
        proof("safari",app)
        field.doubleTap()
        sleep(1)
        field.typeText("55")
        if field.value as? String != "55" {
            field.coordinate(withNormalizedOffset:CGVector(dx:0.87,dy:0.5)).tap()
            field.typeText(String(repeating:XCUIKeyboardKey.delete.rawValue,count:8)+"55")
        }
        proof("saisie",app)
        app.coordinate(withNormalizedOffset:CGVector(dx:0.1,dy:0.2)).tap()
        proof("resultat",app)
        XCTAssertEqual(field.value as? String, "55")
        XCTAssertTrue(app.descendants(matching:.any).matching(NSPredicate(format:"label BEGINSWITH '30 points' OR value BEGINSWITH '30 points'")).firstMatch.exists)
    }
    func testDevis() {
        let app = XCUIApplication(bundleIdentifier:"com.apple.mobilesafari")
        XCUIDevice.shared.system.open(URL(string:"https://mon.high-phone.info/guide-assets/assets/atelier-devis/devis-verrouille.pdf")!)
        let field = app.secureTextFields.firstMatch
        guard field.waitForExistence(timeout:45) else { proof("aucun-champ",app); XCTFail(); return }
        XCUIDevice.shared.press(.home)
        proof("accueil-devis",app)
        app.activate()
        proof("verrou",app)
        field.tap()
        field.typeText("Cadran-24\n")
        sleep(3)
        proof("ouvert",app)
        XCTAssertFalse(field.exists)
    }
}
