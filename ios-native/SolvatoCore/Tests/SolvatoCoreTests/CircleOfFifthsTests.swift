// Beşliler çemberi: 12 dilimin sırası, adlar, donanımlar, 12 tonun majör ve doğal minör dizileri, çalınan sesler ve
// porte çizimi.
import XCTest

@testable import SolvatoCore

final class CircleOfFifthsTests: XCTestCase {
    let slots = CircleOfFifths.slots

    func testOrderAndNames() {
        XCTAssertEqual(slots.count, 12)
        XCTAssertEqual(slots.map(\.outer), ["Do", "Sol", "Re", "La", "Mi", "Si", "Fa♯/Sol♭", "Re♭", "La♭", "Mi♭", "Si♭", "Fa"])
        XCTAssertEqual(
            slots.map(\.inner),
            ["La m", "Mi m", "Si m", "Fa♯ m", "Do♯ m", "Sol♯ m", "Re♯/Mi♭ m", "Si♭ m", "Fa m", "Do m", "Sol m", "Re m"])
        XCTAssertEqual(slots.map(\.angle), stride(from: 0.0, to: 360, by: 30).map { $0 })
        XCTAssertEqual(CircleOfFifths.initialSlot, 0)
        XCTAssertEqual(slots[0].keys[0].title, "Do majör · La minör")
        XCTAssertEqual(slots[0].keys[0].signatureText, "Diyez ya da bemol yok")
        XCTAssertEqual(slots[1].keys[0].title, "Sol majör · Mi minör")
        XCTAssertEqual(slots[1].keys[0].signatureText, "1 diyez: Fa♯")
        XCTAssertEqual(slots[9].keys[0].title, "Mi♭ majör · Do minör")
        XCTAssertEqual(slots[9].keys[0].signatureText, "3 bemol: Si♭ Mi♭ La♭")
        XCTAssertEqual(slots[6].keys.map(\.title), ["Fa♯ majör · Re♯ minör", "Sol♭ majör · Mi♭ minör"])
        XCTAssertEqual(slots[6].keys.map(\.signatureText), ["6 diyez: Fa♯ Do♯ Sol♯ Re♯ La♯ Mi♯", "6 bemol: Si♭ Mi♭ La♭ Re♭ Sol♭ Do♭"])
    }

    func testColors() {
        XCTAssertEqual(slots[0].color, .slate400)
        XCTAssertTrue(slots[1...5].allSatisfy { $0.color == .blue500 })
        XCTAssertTrue(slots[7...11].allSatisfy { $0.color == .pink500 })
        XCTAssertLessThan(slots[1].fillOpacity, slots[5].fillOpacity)
    }

    func testSignatureCountsAroundCircle() {
        // Saat yönünde her adımda bir diyez, ters yönde bir bemol
        let sigs = slots.flatMap { $0.keys.map(\.signature) }
        XCTAssertEqual(sigs, [0, 1, 2, 3, 4, 5, 6, -6, -5, -4, -3, -2, -1])
        // Her tonik bir öncekinin beşli üstü (7 yarım ses)
        let tonics = slots.map { $0.keys[0].major.midi % 12 }
        for i in 1..<12 { XCTAssertEqual((tonics[i] - tonics[i - 1] + 12) % 12, 7, slots[i].outer) }
    }

    func testScales() {
        func names(_ s: [SpelledNote]) -> String { s.map(\.name).joined(separator: " ") }
        let mib = slots[9].keys[0]
        XCTAssertEqual(names(mib.majorScale), "Mi♭ Fa Sol La♭ Si♭ Do Re Mi♭")
        XCTAssertEqual(names(mib.minorScale), "Do Re Mi♭ Fa Sol La♭ Si♭ Do")
        XCTAssertEqual(names(slots[0].keys[0].majorScale), "Do Re Mi Fa Sol La Si Do")
        XCTAssertEqual(names(slots[0].keys[0].minorScale), "La Si Do Re Mi Fa Sol La")
        XCTAssertEqual(names(slots[6].keys[0].majorScale), "Fa♯ Sol♯ La♯ Si Do♯ Re♯ Mi♯ Fa♯")
        XCTAssertEqual(names(slots[6].keys[1].majorScale), "Sol♭ La♭ Si♭ Do♭ Re♭ Mi♭ Fa Sol♭")
        XCTAssertEqual(names(slots[6].keys[1].minorScale), "Mi♭ Fa Sol♭ La♭ Si♭ Do♭ Re♭ Mi♭")
        XCTAssertEqual(names(slots[5].keys[0].minorScale), "Sol♯ La♯ Si Do♯ Re♯ Mi Fa♯ Sol♯")

        let major = [0, 2, 4, 5, 7, 9, 11, 12]
        let minor = [0, 2, 3, 5, 7, 8, 10, 12]
        for slot in slots {
            for k in slot.keys {
                for (scale, steps) in [(k.majorScale, major), (k.minorScale, minor)] {
                    XCTAssertEqual(scale.count, 8)
                    // Yarım ses kalıbı
                    XCTAssertEqual(scale.map { $0.midi - scale[0].midi }, steps, k.title)
                    // Harfler sırayla (her harf bir kez) ve işaretler donanımla aynı
                    XCTAssertEqual(scale.map(\.letter), (0..<8).map { (scale[0].letter + $0) % 7 }, k.title)
                    for n in scale {
                        let inSig = k.accidentalLetters.contains(n.letter)
                        XCTAssertEqual(n.alter, inSig ? (k.signature > 0 ? 1 : -1) : 0, "\(k.title) \(n.name)")
                    }
                }
                XCTAssertEqual((k.minorScale[0].midi - k.majorScale[0].midi + 12) % 12, 9, k.title)
            }
        }
    }

    func testPlaybackPitches() {
        let mib = slots[9].keys[0].majorScale.map(\.pitch)
        XCTAssertEqual(mib.first, Pitch(name: "Re#", octave: 4))
        XCTAssertEqual(mib.last, Pitch(name: "Re#", octave: 5))
        // Sol♭ majörde Do♭5 = Si4
        XCTAssertEqual(slots[6].keys[1].majorScale[3].pitch, Pitch(name: "Si", octave: 4))
        // Fa♯ majörde Mi♯5 = Fa5
        XCTAssertEqual(slots[6].keys[0].majorScale[6].pitch, Pitch(name: "Fa", octave: 5))
        for slot in slots {
            for k in slot.keys {
                for n in k.majorScale + k.minorScale { XCTAssertNotNil(Sounds.noteFreqC4[n.pitch.name], n.name) }
            }
        }
    }

    func testAccessibility() {
        XCTAssertEqual(AccessibilityText.fifthsSlot(slots[1]), "Sol majör, Mi minör, 1 diyez")
        XCTAssertEqual(AccessibilityText.fifthsSlot(slots[0]), "Do majör, La minör, diyez ya da bemol yok")
        XCTAssertEqual(
            AccessibilityText.fifthsSlot(slots[6]), "Fa diyez majör, Re diyez minör, 6 diyez; Sol bemol majör, Mi bemol minör, 6 bemol")
        XCTAssertEqual(AccessibilityText.keyStaff(slots[9].keys[0]), "Porte: Sol anahtarı, 3 bemol")
    }

    func testKeyScaleDrawing() {
        let k = slots[9].keys[0]
        let d = Staves.keyScale(k, notes: k.majorScale, highlight: 2)
        let flats = d.items.filter { if case .glyph("accidentalFlat", _, _, _, _, _, _) = $0 { true } else { false } }
        XCTAssertEqual(flats.count, 3)
        let heads = d.items.compactMap { item -> (Double, Paint)? in
            if case let .glyph("noteheadWhole", _, y, _, fill, _, _) = item { return (y, fill) }
            return nil
        }
        XCTAssertEqual(heads.map(\.0), [80, 75, 70, 65, 60, 55, 50, 45])
        XCTAssertEqual(heads[2].1, .theme(.violetText))
        XCTAssertEqual(heads[0].1, .theme(.notation))
        // Bemol yerleri: Si4 Mi5 La4
        let flatYs = d.items.compactMap { item -> Double? in
            if case let .glyph("accidentalFlat", _, y, _, _, _, _) = item { return y }
            return nil
        }
        XCTAssertEqual(flatYs, [60, 45, 65])
        // Do majör: Do4'te ek çizgi
        let c = slots[0].keys[0]
        let dc = Staves.keyScale(c, notes: c.majorScale)
        XCTAssertTrue(dc.items.contains { if case let .line(_, y1, _, y2, _, _, _) = $0 { y1 == 90 && y2 == 90 } else { false } })
    }
}
