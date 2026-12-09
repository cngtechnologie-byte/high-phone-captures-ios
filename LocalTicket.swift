import XCTest
import Vision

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
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let deadline = Date().addingTimeInterval(35)
        var verified = false
        repeat {
            if springboard.alerts.firstMatch.exists {
                let dismiss = springboard.alerts.buttons.matching(NSPredicate(format: "label IN %@", ["Don’t Allow", "Don’t Allow Once", "Refuser", "Ne pas autoriser"])).firstMatch
                if dismiss.isHittable { dismiss.tap() }
            }
            let screenshot = XCUIScreen.main.screenshot()
            guard let image = screenshot.image.cgImage else { continue }
            let request = VNRecognizeTextRequest()
            try VNImageRequestHandler(cgImage: image).perform([request])
            if request.results?.contains(where: { $0.topCandidates(1).first?.string.contains("STR824") == true }) == true {
                verified = true
                break
            }
            sleep(1)
        } while Date() < deadline
        XCTAssertTrue(verified, "La référence STR824 doit être lisible dans le document ouvert")
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "billet-ouvert-verifier-reference-STR824"
        shot.lifetime = .keepAlways
        add(shot)
    }
}
