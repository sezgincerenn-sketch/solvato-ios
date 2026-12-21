// Öğretmen kodu ekranının kuralları (web TeacherScreen.tsx) ve Gizlilik/Lisanslar metinlerinin pakette olduğu.
import XCTest

@testable import SolvatoCore

final class TeacherLegalTests: XCTestCase {
    func testSanitize() {
        XCTAssertEqual(TeacherFlow.sanitize("abc-defgh"), "ABC-DEFG")
        XCTAssertEqual(TeacherFlow.sanitize("k7m"), "K7M")
        // R31: tire kendiliğinden
        XCTAssertEqual(TeacherFlow.sanitize("k7m2"), "K7M-2")
        XCTAssertEqual(TeacherFlow.sanitize("K7M2QX"), "K7M-2QX")
        XCTAssertEqual(TeacherFlow.sanitize("K7M-"), "K7M")
        XCTAssertEqual(TeacherFlow.sanitize("ç7m 2qx!"), "7M2-QX")
        // 7 haneli yeni kod (ogretmen-kodu-2.md); tire yine üçüncüden sonra
        XCTAssertEqual(TeacherFlow.sanitize("k7m2qxa"), "K7M-2QXA")
        XCTAssertEqual(TeacherFlow.sanitize("K7M-2QXAB"), "K7M-2QXA")
    }

    /// Yapıştırmada 6 ve 7 haneli kod tanınır
    func testPasteBothLengths() {
        XCTAssertEqual(TeacherFlow.pasted("Kod: NN9-97S\nçalış"), "NN9-97S")
        XCTAssertEqual(TeacherFlow.pasted("NN997S"), "NN9-97S")
        XCTAssertEqual(TeacherFlow.pasted("UXE-Y5A7\n\n🎹 Solfado"), "UXE-Y5A7")
        XCTAssertEqual(TeacherFlow.pasted("merhaba UXEY5A7 kod"), "UXE-Y5A7")
        XCTAssertNotNil(TeacherCode.decode(TeacherFlow.pasted("NN9-97S")))
        XCTAssertNotNil(TeacherCode.decode(TeacherFlow.pasted("UXE-Y5A7")))
    }

    /// R30: paylaşım mesajında kod en üstte; mesajın tamamı yapıştırılsa da kod bulunur
    func testShareAndPaste() {
        let setup = TeacherSetup(notes: ["Do", "Re", "Mi"], clef: .bass, level: 2, dailyGoal: 30, keyLabels: true, topics: ["rhythm"])
        let code = TeacherCode.encode(setup)
        let text = TeacherCode.shareText(code: code, setup)
        XCTAssertEqual(text.components(separatedBy: "\n").first, code)
        XCTAssertTrue(text.hasSuffix("Solfado'da Profil › Öğretmen kodu bölümüne bu kodu yapıştır."))
        XCTAssertEqual(TeacherFlow.pasted(text), code)
        XCTAssertEqual(TeacherFlow.pasted(code.lowercased()), code)
        XCTAssertEqual(TeacherFlow.pasted("🎹 Solvato · Öğretmen kodu\nKod: \(code)\n"), code, "eski mesaj biçimi")
        XCTAssertEqual(TeacherFlow.pasted("k7m2"), "K7M-2", "kod bulunmazsa metnin başı")
    }

    func testInitialSetupGoalFallback() {
        var s = Settings()
        s.dailyGoal = 15
        XCTAssertEqual(TeacherFlow.initialSetup(s).dailyGoal, 10)
        s.dailyGoal = 30
        XCTAssertEqual(TeacherFlow.initialSetup(s).dailyGoal, 30)
    }

    func testApply() {
        var s = Settings()
        s.level = 1
        s.levelProgress = LevelProgress(n: 8, c: 7)
        let setup = TeacherSetup(notes: ["Do", "Re", "Mi"], clef: .bass, level: 2, dailyGoal: 30, keyLabels: true, topics: ["rhythm"])
        let code = TeacherCode.encode(setup)
        // Küçük harf ve tiresiz yazılsa da uygulanır, kayıtlı kod temiz biçimdedir
        let r = TeacherFlow.apply(code.lowercased().replacingOccurrences(of: "-", with: ""), to: &s)
        XCTAssertEqual(r?.code, code)
        XCTAssertEqual(r?.setup, setup)
        XCTAssertEqual(s.teacherCode, code)
        XCTAssertEqual(s.notes, ["Do", "Re", "Mi"])
        XCTAssertEqual(s.clef, .bass)
        XCTAssertEqual(s.level, 2)
        XCTAssertEqual(s.dailyGoal, 30)
        XCTAssertTrue(s.keyLabels)
        XCTAssertEqual(s.topics, ["rhythm"])
        XCTAssertEqual(s.levelProgress, LevelProgress(n: 0, c: 0))

        // Seviye aynıysa ilerleme korunur
        s.levelProgress = LevelProgress(n: 3, c: 2)
        _ = TeacherFlow.apply(code, to: &s)
        XCTAssertEqual(s.levelProgress, LevelProgress(n: 3, c: 2))

        let before = s
        XCTAssertNil(TeacherFlow.apply("ZZZ-ZZZ", to: &s))
        XCTAssertEqual(s, before)
    }

    func testToggleTopic() {
        let keys = TeacherCode.topics.map(\.key)
        // Hepsi → birine dokun → yalnız o
        XCTAssertEqual(TeacherFlow.toggleTopic(keys[2], in: []), [keys[2]])
        // Sıra listedeki sıradır
        XCTAssertEqual(TeacherFlow.toggleTopic(keys[0], in: [keys[2]]), [keys[0], keys[2]])
        // Sonuncuyu kaldırınca Hepsi
        XCTAssertEqual(TeacherFlow.toggleTopic(keys[2], in: [keys[2]]), [])
        XCTAssertTrue(TeacherFlow.topicSelected(keys[2], in: [keys[2]]))
        XCTAssertFalse(TeacherFlow.topicSelected(keys[2], in: []))
        XCTAssertFalse(TeacherFlow.topicSelected(keys[2], in: keys))
    }

    func testLegalTexts() {
        XCTAssertEqual(Legal.privacy.map(\.title), ["Özet", "Cihazında tutulan bilgiler", "Hesap", "Kullanım verisi", "Bize yaz", "İzinler", "Paylaşım", "Çocuklar", "KVKK", "Değişiklikler"])
        XCTAssertEqual(Legal.licenses.map(\.name), ["Bravura", "Outfit", "JetBrains Mono"])
        XCTAssertTrue(Legal.licenses.allSatisfy { ($0.text ?? "").count > 500 })
    }
}

/// Ayarlar › Yardım ve destek (kullanici-testi-revize.md madde 10): sorular ve cevaplardaki kurallar uygulamayla aynı
final class HelpContentTests: XCTestCase {
    func testItems() {
        XCTAssertEqual(AppView.help.title, "Yardım ve destek")
        XCTAssertTrue(AppView.help.swipesBack)
        XCTAssertFalse(AppView.help.countsStudyTime)
        XCTAssertEqual(
            HelpContent.items.map(\.question),
            [
                "Günlük hedef ve seri nasıl işler?", "Seviyem nasıl yükselir?", "Öğretmen kodu nedir, nasıl kullanılır?",
                "Haftalık raporu öğretmenime nasıl gönderirim?", "Ana ekrana widget nasıl eklenir?", "Ses gelmiyor, ne yapmalıyım?",
                "Verilerim nerede, silinir mi?",
            ])
        XCTAssertTrue(HelpContent.items[1].answer.contains("son 50 sorunun en az %80'ini"))
        XCTAssertEqual(AccessibilityText.disclosure(expanded: true), "genişletilmiş")
        XCTAssertEqual(AccessibilityText.disclosure(expanded: false), "daraltılmış")
    }
}

/// "Bize yaz" formu (kullanici-testi-revize-2.md §4): metinler, denetim, giden gövde
final class SupportTests: XCTestCase {
    func testTexts() {
        XCTAssertEqual(SupportContent.title, "Bize yaz")
        XCTAssertEqual(AppView.contact.title, "Bize yaz")
        XCTAssertEqual(SupportContent.intro, "Bir sorun ya da önerin mi var? Yaz, okuyalım.")
        XCTAssertEqual(SupportContent.counter(String(repeating: "a", count: 120)), "120/1000")
        XCTAssertEqual(SupportContent.limited(String(repeating: "a", count: 1200)).count, 1000)
        XCTAssertEqual(SupportContent.resultText(.sent), "Mesajın bize ulaştı. Teşekkürler!")
        XCTAssertEqual(
            SupportContent.resultText(.offline), "İnternet bağlantısı yok. Mesajın burada duruyor; bağlanınca yeniden gönder.")
        XCTAssertTrue(SupportContent.clearsForm(.sent))
        XCTAssertFalse(SupportContent.clearsForm(.offline))
        XCTAssertEqual(SupportContent.result(status: 201), .sent)
        XCTAssertEqual(SupportContent.result(status: 429), .tooMany)
        XCTAssertEqual(SupportContent.result(status: 500), .failed)
        // Adresimiz hiçbir metinde yok
        let all = [SupportContent.intro, SupportContent.emailLabel, SupportContent.emailNote, HelpContent.contactNote]
        XCTAssertFalse(all.contains { $0.contains("@") })
    }

    func testValidation() {
        XCTAssertTrue(SupportContent.isValidEmail(""))
        XCTAssertTrue(SupportContent.isValidEmail(" veli@ornek.com "))
        XCTAssertFalse(SupportContent.isValidEmail("veli"))
        XCTAssertFalse(SupportContent.isValidEmail("@ornek.com"))
        XCTAssertFalse(SupportContent.isValidEmail("ve li@ornek.com"))
        XCTAssertFalse(SupportContent.isValidEmail("a@b@c"))
        XCTAssertFalse(SupportContent.canSend(message: "   ", email: ""), "boş mesajda pasif")
        XCTAssertTrue(SupportContent.canSend(message: "Ses gelmiyor", email: ""))
        XCTAssertFalse(SupportContent.canSend(message: "Ses gelmiyor", email: "yanlis"))
        XCTAssertFalse(SupportContent.canSend(message: String(repeating: "a", count: 1001), email: ""))
    }

    /// Yalnız mesaj, (varsa) e-posta, sürümler ve cihaz türü gider; kimlik ya da ad yok
    func testBody() {
        let b = SupportContent.body(message: "  Ses gelmiyor\n", email: "", appVersion: "1.0 (2042)", iosVersion: "26.1", form: .tablet)
        XCTAssertEqual(b.serialized, #"{"message":"Ses gelmiyor","app":"1.0 (2042)","ios":"26.1","form":"tablet"}"#)
        let e = SupportContent.body(message: "Merhaba", email: " veli@ornek.com ", appVersion: "1.0", iosVersion: "26.1", form: .phone)
        XCTAssertEqual(e.object?.keys, ["message", "email", "app", "ios", "form"])
        XCTAssertEqual(e["email"]?.string, "veli@ornek.com")
    }
}
