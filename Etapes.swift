import XCTest
final class Etapes: XCTestCase {
    let maps = XCUIApplication(bundleIdentifier:"com.apple.Maps")
    func record(_ name:String) {
        sleep(3)
        let a = XCTAttachment(screenshot:XCUIScreen.main.screenshot())
        a.name = name
        let b = XCTAttachment(string:maps.debugDescription)
        for x in [a,b] { x.lifetime = .keepAlways; add(x) }
    }
    func testStops() {
        maps.launch()
        sleep(4)
        for label in ["Continuer","Continue","Autoriser lorsque l?app est active","Plus tard","OK"] {
            let item = maps.buttons[label].firstMatch
            if item.exists && item.isHittable { item.tap(); sleep(2) }
        }
        let url = "https://maps.apple.com/directions?destination=Obernai%2CFrance&waypoint=Gare%20de%20Strasbourg%2CFrance&waypoint=Molsheim%2CFrance&mode=driving"
        XCUIDevice.shared.system.open(URL(string:url)!)
        sleep(12)
        let warning = maps.buttons["OK"].firstMatch
        for _ in 0..<3 {
            if warning.waitForExistence(timeout:4) {
                let rect = warning.frame
                let screen = maps.frame
                maps.coordinate(withNormalizedOffset:CGVector(dx:rect.midX/screen.width,dy:rect.midY/screen.height)).tap()
                sleep(3)
            } else { break }
        }
        guard !warning.exists else { record("alerte"); XCTFail("Alert"); return }
        record("ordre")
        let sheet = maps.coordinate(withNormalizedOffset:CGVector(dx:0.51,dy:0.73))
        sheet.press(forDuration:0.15,thenDragTo:maps.coordinate(withNormalizedOffset:CGVector(dx:0.51,dy:0.1)))
        record("trajets")
        let start = maps.buttons.matching(NSPredicate(format:"label BEGINSWITH[c] 'Go' OR label BEGINSWITH[c] 'Aller' OR label BEGINSWITH[cd] 'Demarrer' OR label BEGINSWITH[c] 'Start' OR label BEGINSWITH[c] 'En route' OR label BEGINSWITH[c] 'C’est parti'")).firstMatch
        if !start.waitForExistence(timeout:5) {
            maps.coordinate(withNormalizedOffset:CGVector(dx:0.7,dy:0.85)).press(forDuration:0.1,thenDragTo:maps.coordinate(withNormalizedOffset:CGVector(dx:0.7,dy:0.23)))
            record("options")
        }
        guard start.waitForExistence(timeout:10) else {record("diagnostic"); XCTFail("No route");return}
        start.tap()
        sleep(5)
        if warning.exists && warning.isHittable {warning.tap()}
        record("guidage")
    }
}

