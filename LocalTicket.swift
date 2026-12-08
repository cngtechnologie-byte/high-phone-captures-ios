import XCTest

final class LocalTicket: XCTestCase {
    let files = XCUIApplication(bundleIdentifier: "com.apple.DocumentsApp")

    func find(_ labels: [String]) -> XCUIElement? {
        let p = NSPredicate(format: "label IN %@", labels)
        return files.descendants(matching: .any).matching(p).allElementsBoundByIndex.first { $0.isHittable && !$0.frame.isEmpty }
    }

    func testOpenLocalTicket() throws {
        XCUIDevice.shared.press(.home)
        files.activate()
        find(["Explorer", "Parcourir", "Browse"])?.tap()
        find(["Sur mon iPhone", "On My iPhone"])?.tap()
        let label = NSPredicate(format: "label CONTAINS[c] %@", "Billet-temoin")
        let ticket = files.descendants(matching: .any).matching(label).firstMatch
        guard ticket.waitForExistence(timeout: 20) else {
            XCTFail("Billet témoin absent du dossier local")
            return
        }
        ticket.tap()
        sleep(3)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "billet-ouvert-verifier-reference-STR824"
        shot.lifetime = .keepAlways
        add(shot)
    }
}
