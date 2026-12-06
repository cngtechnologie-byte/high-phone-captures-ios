import XCTest

final class OfflineMaps: XCTestCase {
    let maps = XCUIApplication(bundleIdentifier: "com.apple.Maps")

    func control(_ labels: [String], timeout: TimeInterval = 10) throws -> XCUIElement {
        let query = maps.descendants(matching: .any).matching(NSPredicate(format: "label IN[c] %@", labels))
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if let item = query.allElementsBoundByIndex.first(where: { $0.isHittable && !$0.frame.isEmpty }) { return item }
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        } while Date() < deadline
        throw NSError(domain: "OfflineMaps", code: 1, userInfo: [NSLocalizedDescriptionKey: labels.joined(separator: " / ")])
    }

    override func tearDown() {
        let attachment = XCTAttachment(string: maps.debugDescription)
        attachment.lifetime = .keepAlways
        add(attachment)
        super.tearDown()
    }

    func testDownloadAndRoute() throws {
        XCUIDevice.shared.press(.home)
        maps.launch()
        for label in ["Continuer", "Autoriser lorsque l’app est active", "Continue", "Plus tard", "Not Now"] {
            if let button = try? control([label], timeout: 2) { button.tap() }
        }
        let search = maps.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 12))
        search.tap()
        search.typeText("Strasbourg\n")
        if (try? control(["Télécharger", "Download"], timeout: 5)) == nil {
            try control(["Strasbourg"]).tap()
        }
        if let more = try? control(["Plus", "More"], timeout: 2),
           (try? control(["Télécharger", "Download"], timeout: 1)) == nil { more.tap() }
        try control(["Télécharger", "Télécharger le plan", "Download", "Download Map"]).tap()
        let selector = maps.otherElements["OfflineRegionSelector"]
        XCTAssertTrue(selector.waitForExistence(timeout: 20))
        let download = maps.buttons.matching(identifier: "Download").firstMatch
        XCTAssertTrue(download.waitForExistence(timeout: 15))
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "enabled == true AND hittable == true"), object: download)
        guard XCTWaiter.wait(for: [ready], timeout: 120) == .completed else {
            XCTFail("Le téléchargement ne devient pas disponible"); return
        }
        download.tap()
        let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: selector)
        guard XCTWaiter.wait(for: [dismissed], timeout: 60) == .completed else {
            XCTFail("Le sélecteur reste affiché après confirmation"); return
        }
        for label in ["Fermer", "Terminé", "Close", "Done"] {
            if let close = try? control([label], timeout: 1) { close.tap(); break }
        }
        // Stop if the downloaded map or the offline-only setting cannot be verified.
        let profile = maps.buttons["userProfileButton"]
        XCTAssertTrue(profile.waitForExistence(timeout: 20))
        profile.tap()
        try control(["Plans hors ligne", "Offline Maps"]).tap()
        _ = try control(["Strasbourg"], timeout: 120)
        let toggle = maps.cells.matching(NSPredicate(format: "label BEGINSWITH[c] %@", "Utiliser les plans hors ligne uniquement")).firstMatch
        let available = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == true AND enabled == true"), object: toggle)
        guard XCTWaiter.wait(for: [available], timeout: 900) == .completed else {
            XCTFail("Téléchargement inachevé ou réglage hors ligne indisponible")
            return
        }
        if toggle.value as? String != "1" {
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        }
        let active = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "1"), object: toggle)
        guard XCTWaiter.wait(for: [active], timeout: 15) == .completed else {
            XCTFail("Le mode hors ligne reste désactivé"); return
        }
        let route = try XCTUnwrap(URL(string: "https://maps.apple.com/?saddr=Gare+de+Strasbourg&daddr=Place+Kleber,Strasbourg&dirflg=w"))
        maps.open(route)
        _ = try control(["Aller", "Go", "Démarrer"], timeout: 30)
        let proof = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        proof.name = "itineraire-mode-plans-hors-ligne"
        proof.lifetime = .keepAlways
        add(proof)
    }
}
