// Ekran görüntüsü testleri: her ekranı koyu ve açık temada açar, görüntüyü test sonucuna ekler.
// Codemagic bu görüntüleri cihaz adıyla birlikte derleme çıktısına koyar (scripts/native-ekranlar.py).
// Yeni ekran geldikçe buraya bir adım eklenir; web'deki aynı durumun görüntüsüyle yan yana karşılaştırılır.
import XCTest

final class ScreenshotTests: XCTestCase {
    @MainActor
    func testDesignSystem() {
        continueAfterFailure = false
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            let app = try! launch(theme: theme, designSystem: true)
            let screen = app.descendants(matching: .any)["tasarim-sistemi"]
            XCTAssertTrue(screen.waitForExistence(timeout: 10), "tasarım sistemi ekranı açılmadı")
            // Simülatörün ilk açılış bildirimleri (ör. Apple Intelligence) kaybolsun
            if theme == "dark" { Thread.sleep(forTimeInterval: 8) }
            // Ekran uzun: her kısa kaydırmada bir görüntü (iPad'de son görüntüler tekrar edebilir)
            for shot in 1...12 {
                if shot > 1 { app.swipeUp(velocity: .slow) }
                snap("tasarim-\(shot)-\(tr)")
            }
            app.terminate()
        }
    }

    /// Pratik ekranı, web referans görüntüleriyle aynı adlar ve aynı veri (scripts/referans.mjs senaryoları)
    @MainActor
    func testPratik() throws {
        continueAfterFailure = false
        for name in ["pratik-yeni", "pratik", "pratik-ogretmen", "pratik-hedef-tamam", "pratik-alt"] {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10), "\(name): Pratik açılmadı")
                if name == "pratik-alt" {
                    for _ in 0..<4 { app.swipeUp() }
                }
                Thread.sleep(forTimeInterval: 0.6)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// İlk açılış tanıtımı (tanitim.md, kullanici-testi-revize.md): giriş ve ad, iki deneme (doğru tuştan 1 sn sonra
    /// kendiliğinden ilerler), öğretmen sorusu
    @MainActor
    func testTanitim() throws {
        continueAfterFailure = false
        let tries = ["Gizlilik politikasını okudum", "Başla", "Do tuşu", "+1.4", "Sol tuşu", "+1.4"]
        let steps: [(String, [String])] = [
            ("tanitim-0-giris", []),
            ("tanitim-0-onay", ["Gizlilik politikasını okudum"]),
            ("tanitim-1-deneme", ["Gizlilik politikasını okudum", "Başla"]),
            ("tanitim-1-yanlis", ["Gizlilik politikasını okudum", "Başla", "Mi tuşu"]),
            ("tanitim-1-dogru", ["Gizlilik politikasını okudum", "Başla", "Do tuşu"]),
            ("tanitim-2-sol", ["Gizlilik politikasını okudum", "Başla", "Do tuşu", "+1.4"]),
            ("tanitim-3-ogretmen", tries),
        ]
        try runTanitim(steps)
    }

    /// Karşılama (hesap.md Revize 1): ilk ekran (Misafir / Google / Apple), Gizlilik Politikası ve Misafir → tanıtım
    @MainActor
    func testKarsilama() throws {
        continueAfterFailure = false
        let shots: [(String, String?)] = [
            ("karsilama", nil), ("karsilama-gizlilik", "Gizlilik Politikası"), ("karsilama-misafir", "Misafir olarak devam et"),
        ]
        for (name, tap) in shots {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: "karsilama")
                let guest = app.buttons["Misafir olarak devam et"]
                try must(app, guest, "\(name): karşılama açılmadı", shot: "\(name)-hata-\(tr)")
                if let tap {
                    app.buttons[tap].tap()
                    Thread.sleep(forTimeInterval: 0.8)
                }
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Tanıtımın ikinci yarısı (10 dakikalık test sınırına sığsın diye ayrı): Ayarların (üst, alt, saat çarkı), geri, hazır
    @MainActor
    func testTanitimDevam() throws {
        continueAfterFailure = false
        let base = ["Gizlilik politikasını okudum", "Başla", "Do tuşu", "+1.4", "Sol tuşu", "+1.4", "Devam"]
        let steps: [(String, [String])] = [
            ("tanitim-4-ayarlar", base),
            ("tanitim-4-ayarlar-alt", base + ["^"]),
            ("tanitim-4-saat", base + ["^", "Hatırlatma saati"]),
            ("tanitim-4-geri", base + ["Geri"]),
            ("tanitim-5-hazir", base + ["^", "⏻Günlük hatırlatma", "Devam"]),
        ]
        try runTanitim(steps)
    }

    /// Tanıtımdan öğretmen yolu (10 dakikalık test sınırına sığsın diye ayrı): öğretmen kodu ekranı hazırlama ve
    /// bağlantıyla kod girme bölümü
    @MainActor
    func testTanitimOgretmen() throws {
        continueAfterFailure = false
        let tries = ["Gizlilik politikasını okudum", "Başla", "Do tuşu", "+1.4", "Sol tuşu", "+1.4"]
        try runTanitim([
            ("ogretmen-kodu-hazirla", tries + ["Ben öğretmenim", "Devam"]),
            ("ogretmen-kodu-gir", tries + ["Ben öğretmenim", "Devam", "Öğrenci misin?"]),
        ])
    }

    @MainActor
    private func runTanitim(_ steps: [(String, [String])]) throws {
        for (name, taps) in steps {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                // Bütün tanıtım senaryoları aynı: boş kayıt, tanıtım açık
                let app = try launch(theme: theme, scenario: "tanitim-1-merhaba")
                try must(app, app.buttons["Atla"], "\(name): tanıtım açılmadı", shot: "\(name)-hata-\(tr)")
                for label in taps {
                    // "+1.4": bekle (denemede kendiliğinden geçiş); "^": yukarı kaydır
                    if label.hasPrefix("+") {
                        Thread.sleep(forTimeInterval: Double(label.dropFirst()) ?? 1)
                        continue
                    }
                    // "⏻Ad": anahtar (Switch) öğesi
                    if label.hasPrefix("⏻") {
                        let sw = app.switches[String(label.dropFirst())].firstMatch
                        try must(app, sw, "\(name): \(label) yok", shot: "\(name)-hata-\(tr)", timeout: 3)
                        sw.tap()
                        Thread.sleep(forTimeInterval: 0.35)
                        continue
                    }
                    if label == "^" {
                        app.swipeUp()
                        Thread.sleep(forTimeInterval: 0.4)
                        continue
                    }
                    let b = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", label)).firstMatch
                    try must(app, b, "\(name): \(label) yok", shot: "\(name)-hata-\(tr)", timeout: 3)
                    b.tap()
                    Thread.sleep(forTimeInterval: 0.35)
                }
                if name.hasPrefix("ogretmen-kodu") || name == "tanitim-4-saat" { Thread.sleep(forTimeInterval: 0.5) }
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Ana sayfa ipuçları: ilk adım ve son adım (web "pratik-ipucu-1", "pratik-ipucu-5")
    @MainActor
    func testIpucu() throws {
        continueAfterFailure = false
        for (name, nexts) in [("pratik-ipucu-1", 0), ("pratik-ipucu-5", 4)] {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                try must(app, app.buttons["Sıradaki"], "\(name): ipucu açılmadı", shot: "\(name)-hata-\(tr)")
                for _ in 0..<nexts {
                    app.buttons["Sıradaki"].tap()
                    Thread.sleep(forTimeInterval: 0.4)
                }
                Thread.sleep(forTimeInterval: 0.4)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Açılış animasyonu: başta, ortada (tuşlar) ve sonda (web referansı "acilis" son karesi)
    @MainActor
    func testAcilis() throws {
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            let app = try launch(theme: theme, scenario: "acilis")
            Thread.sleep(forTimeInterval: 0.9)
            snap("acilis-orta-\(tr)")
            Thread.sleep(forTimeInterval: 0.8)
            snap("acilis-\(tr)")
            app.terminate()
        }
    }

    /// Soru turu: Pratik'ten konu kartına dokunup tur açılır (web referans senaryolarıyla aynı adlar ve adımlar)
    /// İki teste bölünür (12 senaryo × 2 tema 10 dakika sınırını aşıyor): Sol anahtarı adımları ve diğer konular
    @MainActor
    func testSoru() throws { try quizShots(Array(Self.quizSteps.prefix(5)) + Array(Self.quizSteps.suffix(2))) }

    /// Soru turu: diğer konular (Diyez & Bemol, Ritim, Terim, Yazım, Kulak)
    @MainActor
    func testSoruKonular() throws { try quizShots(Array(Self.quizSteps.dropFirst(5).dropLast(2))) }

    /// (senaryo, dokunulacak konu, sonra yapılacak: ipucu / yanlis / dogru / cikis / boş)
    static let quizSteps: [(String, String, String)] = [
        ("soru-nota", "Sol Anahtarı", ""),
        ("soru-nota-ipucu", "Sol Anahtarı", "ipucu"),
        ("soru-nota-yanlis", "Sol Anahtarı", "yanlis"),
        ("soru-nota-dogru", "Sol Anahtarı", "dogru"),
        ("soru-nota-siklar", "Fa Anahtarı", ""),
        ("soru-diyez", "Diyez & Bemol", ""),
        ("soru-ritim", "Ritim & Ölçü", ""),
        ("soru-terim", "Müzik Terimleri", ""),
        ("soru-yazim", "Nota Yazımı", ""),
        ("soru-kulak", "Kulak", ""),
        ("soru-sure", "Sol Anahtarı", ""),
        ("soru-cikis", "Sol Anahtarı", "cikis"),
    ]

    @MainActor
    private func quizShots(_ steps: [(String, String, String)]) throws {
        continueAfterFailure = false
        for (name, topic, action) in steps {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10), "\(name): Pratik açılmadı")
                let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", topic)).firstMatch
                // Kart görünene kadar kaydır (alttaki konular ilk ekranda yok)
                for _ in 0..<6 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
                card.tap()
                XCTAssertTrue(app.buttons["Turdan çık"].waitForExistence(timeout: 5), "\(name): soru açılmadı")
                switch action {
                case "ipucu": app.buttons["İpucu"].firstMatch.tap()
                case "yanlis": answerUntil(app, wrong: true)
                case "dogru": answerUntil(app, wrong: false)
                case "cikis":
                    // Çıkış onayı yalnız cevap verilmişse açılır (tur-ekranlari.md): önce bir yanlış cevap
                    answerUntil(app, wrong: true)
                    app.buttons["Turdan çık"].firstMatch.tap()
                default: break
                }
                Thread.sleep(forTimeInterval: 0.5)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// İlerleme sekmesi (web "ilerleme-bos", "ilerleme", "ilerleme-alt")
    @MainActor
    func testIlerleme() throws {
        continueAfterFailure = false
        for name in ["ilerleme-bos", "ilerleme", "ilerleme-alt"] {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
                tapTab(app, "İlerleme")
                Thread.sleep(forTimeInterval: 0.6)
                if name == "ilerleme-alt" { for _ in 0..<5 { app.swipeUp() } }
                Thread.sleep(forTimeInterval: 0.4)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Profil ve Ayarlar (web "profil", "profil-alt", "ayarlar", "ayarlar-alt")
    /// Ana sayfadaki seviye kartı Ayarlar'ı seviye penceresi açık olarak açar (kullanici-testi-revize-2.md §3)
    @MainActor
    func testSeviyeKarti() throws {
        continueAfterFailure = false
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            let app = try launch(theme: theme, scenario: "ayarlar")
            XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
            let card = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Seviye:'")).firstMatch
            try must(app, card, "seviye kartı yok", shot: "seviye-karti-hata-\(tr)", timeout: 5)
            card.tap()
            Thread.sleep(forTimeInterval: 1.2)
            snap("seviye-karti-\(tr)")
            app.terminate()
        }
    }

    @MainActor
    func testProfilAyarlar() throws { try profileShots(["profil", "profil-alt", "ayarlar", "ayarlar-alt"]) }

    /// Ayarlar ayrıntıları (ayarlar.md): seçim penceresi (Günlük hedef), Çalışılacak notalar ekranı, sıfırlama onayı.
    /// Ayrı test: hepsi birlikte 10 dakika sınırını aşıyor.
    @MainActor
    func testAyarlarDetay() throws { try profileShots(["ayarlar-pencere", "ayarlar-notalar", "ayarlar-sifirla"]) }

    @MainActor
    private func profileShots(_ names: [String]) throws {
        continueAfterFailure = false
        for name in names {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name.hasPrefix("profil") ? name : "ayarlar")
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
                tapTab(app, "Profil")
                Thread.sleep(forTimeInterval: 0.5)
                if name.hasPrefix("ayarlar") {
                    app.buttons["Ayarlar"].firstMatch.tap()
                    Thread.sleep(forTimeInterval: 0.5)
                }
                if name.hasSuffix("-alt") { for _ in 0..<6 { app.swipeUp() } }
                let tap: String? = ["ayarlar-pencere": "Günlük hedef", "ayarlar-notalar": "Çalışılacak notalar", "ayarlar-sifirla": "İlerlemeyi sıfırla"][name]
                if let tap {
                    let b = app.buttons[tap].firstMatch
                    for _ in 0..<8 where !(b.exists && b.isHittable) { app.swipeUp() }
                    try must(app, b, "\(name): \(tap) yok", shot: "\(name)-hata-\(tr)", timeout: 3)
                    b.tap()
                    Thread.sleep(forTimeInterval: 0.6)
                }
                Thread.sleep(forTimeInterval: 0.4)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Öğretmen kodu, Gizlilik ve Lisanslar (web "ogretmen-kodu…", "gizlilik", "lisanslar"): öğretmen kodu Profil'deki
    /// karttan, Gizlilik ve Lisanslar Profil › Ayarlar'dan açılır
    @MainActor
    func testOgretmenHukuk() throws { try teacherLegalShots(["ogretmen-kodu", "ogretmen-kodu-alt", "ogretmen-kodu-hata", "ogretmen-kodu-uygulandi"]) }

    /// Gizlilik ve Lisanslar (Profil › Ayarlar'dan); ayrı test: 10 dakika sınırı
    @MainActor
    func testHukuk() throws { try teacherLegalShots(["gizlilik", "lisanslar", "yardim", "yardim-acik"]) }

    /// Yardım ve destek › Bize yaz: simülatörde e-posta uygulaması yok, adres ve "Kopyala" görünür
    @MainActor
    func testBizeYaz() throws { try teacherLegalShots(["bize-yaz"]) }

    @MainActor
    private func teacherLegalShots(_ names: [String]) throws {
        continueAfterFailure = false
        func open(_ app: XCUIApplication, _ row: String) {
            XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
            tapTab(app, "Profil")
            Thread.sleep(forTimeInterval: 0.5)
            if row != "Öğretmen kodu" {
                app.buttons["Ayarlar"].firstMatch.tap()
                Thread.sleep(forTimeInterval: 0.5)
            }
            let link = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", row)).firstMatch
            for _ in 0..<8 where !(link.exists && link.isHittable) { app.swipeUp() }
            link.tap()
            Thread.sleep(forTimeInterval: 0.6)
        }
        for name in names {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                // Yardım ekranları Gizlilik'in verisiyle açılır
                let app = try launch(theme: theme, scenario: name.hasPrefix("yardim") || name.hasPrefix("bize-yaz") ? "gizlilik" : name)
                switch name {
                case "gizlilik": open(app, "Gizlilik")
                case "yardim": open(app, "Yardım ve destek")
                case "yardim-acik":
                    open(app, "Yardım ve destek")
                    app.buttons["Seviyem nasıl yükselir?"].firstMatch.tap()
                    Thread.sleep(forTimeInterval: 0.4)
                case "lisanslar": open(app, "Lisanslar")
                case "bize-yaz":
                    open(app, "Yardım ve destek")
                    let b = app.buttons["Bize yaz"].firstMatch
                    for _ in 0..<6 where !(b.exists && b.isHittable) { app.swipeUp() }
                    b.tap()
                    Thread.sleep(forTimeInterval: 0.6)
                    XCTAssertTrue(app.buttons["Kopyala"].waitForExistence(timeout: 5), "adres ekranı açılmadı")
                default:
                    open(app, "Öğretmen kodu")
                    let field = app.textFields["Öğretmen kodu"]
                    XCTAssertTrue(field.waitForExistence(timeout: 5), "öğretmen kodu ekranı açılmadı")
                    if name == "ogretmen-kodu-alt" { for _ in 0..<6 { app.swipeUp() } }
                    if name == "ogretmen-kodu-hata" || name == "ogretmen-kodu-uygulandi" {
                        var code = "ABC-DEF"
                        if name == "ogretmen-kodu-uygulandi" {
                            let shown = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Öğrencinin gireceği kod '")).firstMatch
                            code = String(shown.label.suffix(8))
                        }
                        field.tap()
                        // Kullanıcı gibi tiresiz ve harf harf: kutu tireyi kendisi ekler (R31); hızlı yazınca simülatörde
                        // yeniden yazılan metinden sonraki harfler düşebiliyor (70021c6 koşusunda "32V" kaldı)
                        for ch in code where ch != "-" {
                            field.typeText(String(ch))
                            Thread.sleep(forTimeInterval: 0.15)
                        }
                        app.buttons["Uygula"].tap()
                        Thread.sleep(forTimeInterval: 0.5)
                    }
                }
                Thread.sleep(forTimeInterval: 0.4)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Çalışma sekmesi (web "calisma", "calisma-arama", "calisma-kaldigin-yer")
    @MainActor
    func testCalisma() throws {
        continueAfterFailure = false
        for name in ["calisma", "calisma-arama", "calisma-kaldigin-yer"] {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Öğren"].waitForExistence(timeout: 10))
                tapTab(app, "Öğren")
                let field = app.textFields["Konu ara"]
                XCTAssertTrue(field.waitForExistence(timeout: 5), "Öğren açılmadı")
                if name == "calisma-arama" {
                    field.tap()
                    field.typeText("legato")
                }
                Thread.sleep(forTimeInterval: 0.5)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Çalışma dersleri (web "ders-<id>"): Çalışma'dan başlığa dokunarak açılır (19 ders). İki teste bölünür: 19 ders ×
    /// 2 tema tek testte simülatörün 10 dakikalık sınırını aşıyor.
    @MainActor
    func testDersler() throws {
        try lessonShots(Self.lessons.filter { !$0.0.hasPrefix("terms-") && !$0.0.hasPrefix("rhythm-") && !Self.januaryLessons.contains($0.0) })
    }

    /// Ritim ve terim dersleri (testDersler'in ikinci yarısı)
    @MainActor
    func testDerslerRitimTerim() throws {
        try lessonShots(Self.lessons.filter { ($0.0.hasPrefix("terms-") || $0.0.hasPrefix("rhythm-")) && !Self.januaryLessons.contains($0.0) })
    }

    /// Kelimelerle ritim ve Beşliler çemberi (ogren-ritim-besliler.md); Beşliler çemberinde Mi♭ dilimi de seçilir
    @MainActor
    func testDerslerOcak() throws {
        try lessonShots(Self.lessons.filter { Self.januaryLessons.contains($0.0) })
        continueAfterFailure = false
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            let app = try launch(theme: theme, scenario: "ders-chords-fifths")
            XCTAssertTrue(app.buttons["Öğren"].waitForExistence(timeout: 10))
            tapTab(app, "Öğren")
            let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Beşliler çemberi")).firstMatch
            XCTAssertTrue(row.waitForExistence(timeout: 5), "ders satırı yok: Beşliler çemberi")
            for _ in 0..<8 where !row.isHittable { app.swipeUp() }
            row.tap()
            let slice = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Mi bemol majör")).firstMatch
            XCTAssertTrue(slice.waitForExistence(timeout: 5), "Mi♭ dilimi yok")
            slice.tap()
            Thread.sleep(forTimeInterval: 0.6)
            snap("ders-chords-fifths-mib-\(tr)")
            app.terminate()
        }
    }

    /// Güncellemeden sonra alttan açılan "Solfado'da yenilikler" (yenilikler.md): üç sayfa; "Dene" o özelliği açar
    @MainActor
    func testYenilikler() throws {
        continueAfterFailure = false
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            for (i, (feature, title)) in [
                ("Kelimelerle ritim", "Kelimelerle ritim"), ("Beşliler çemberi", "Beşliler çemberi"),
                ("Bağlantıyla meydan oku", "Arkadaşına meydan oku"),
            ].enumerated() {
                let app = try configuredApp(theme: theme, scenario: "pratik")
                app.launchEnvironment["SOLVATO_SENARYO_YENILIK"] = "1"
                app.launch()
                for _ in 0..<i {
                    try must(app, app.buttons["Sıradaki"], "yenilikler yok", shot: "yenilikler-hata-\(theme)")
                    app.buttons["Sıradaki"].tap()
                    Thread.sleep(forTimeInterval: 0.6)
                }
                let tryIt = app.buttons["Dene: \(feature)"]
                try must(app, tryIt, "yenilikler sayfası yok: \(feature)", shot: "yenilikler-hata-\(theme)")
                Thread.sleep(forTimeInterval: 0.6)
                snap("yenilikler-\(i + 1)-\(tr)")
                tryIt.tap()
                XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 5), "açılmadı: \(title)")
                app.terminate()
            }
        }
    }

    static let januaryLessons: Set<String> = ["rhythm-cities", "chords-fifths"]

    /// Dersler: kimlik (senaryo ders-<id>) ve Öğren listesindeki başlık
    static let lessons: [(String, String)] = [
        ("notes-treble", "Sol anahtarı notaları"), ("notes-bass", "Fa anahtarı notaları"),
        ("mnemonic-treble", "Kolay hatırla: Sol anahtarı"), ("mnemonic-bass", "Kolay hatırla: Fa anahtarı"),
        ("accidentals", "Diyez ve bemol"),
        ("chords-build", "Majör ve minör nasıl kurulur"), ("chords-1", "Akor kartları: Başlangıç"),
        ("chords-2", "Akor kartları: Orta"), ("chords-3", "Akor kartları: İleri"), ("chords-4", "Akor kartları: Uzman"),
        ("chords-fifths", "Beşliler çemberi"),
        ("rhythm-values", "Nota değerleri"), ("rhythm-rests", "Sus işaretleri"), ("rhythm-dotted", "Noktalı notalar"),
        ("rhythm-cities", "Kelimelerle ritim"),
        ("terms-Dinamikler", "Dinamikler"), ("terms-Tempo", "Tempo"), ("terms-Değişim işaretleri", "Değişim işaretleri"),
        ("terms-Artikülasyon", "Artikülasyon"), ("terms-İfade", "İfade"), ("terms-Yapısal İşaretler", "Yapısal İşaretler"),
    ]

    @MainActor
    private func lessonShots(_ lessons: [(String, String)]) throws {
        continueAfterFailure = false
        for (id, title) in lessons {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: "ders-\(id)")
                XCTAssertTrue(app.buttons["Öğren"].waitForExistence(timeout: 10))
                tapTab(app, "Öğren")
                let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
                XCTAssertTrue(row.waitForExistence(timeout: 5), "ders satırı yok: \(title)")
                for _ in 0..<8 where !row.isHittable { app.swipeUp() }
                row.tap()
                Thread.sleep(forTimeInterval: 0.6)
                snap("ders-\(id)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Oyunlar (web "oyunlar…", "gunun-oyunu…", "meydan-oku…", "oyun-sonucu-…"): Pratik'teki Oyunlar kartından
    @MainActor
    func testOyunlar() throws {
        try gameShots([
            ("oyunlar", []), ("oyunlar-oynandi", []),
            ("gunun-oyunu", ["Günün meydan okuması"]), ("gunun-oyunu-oynandi", ["Günün meydan okuması"]),
            ("meydan-oku", ["Arkadaşına meydan oku"]), ("meydan-oku-hata", ["Arkadaşına meydan oku"]),
        ])
    }

    /// Oyun sonuçları (tur oynanır) ve akor düellosu; ayrı test: 10 senaryo × 2 tema 10 dakika sınırını aşıyor
    @MainActor
    func testOyunSonuclari() throws {
        try gameShots([
            ("oyun-sonucu-gunluk", ["Günün meydan okuması", "Oyna"]), ("oyun-sonucu-kod", ["Arkadaşına meydan oku", "Başla"]),
            ("duello-kurulum", ["Akor düellosu"]), ("duello-oyun", ["Akor düellosu", "Başlayalım"]),
        ])
    }

    @MainActor
    private func gameShots(_ steps: [(String, [String])]) throws {
        continueAfterFailure = false
        executionTimeAllowance = 1800
        for (name, taps) in steps {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
                let games = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Oyunlar'")).firstMatch
                for _ in 0..<8 where !(games.exists && games.isHittable) { app.swipeUp() }
                try must(app, games, "\(name): Oyunlar kartı yok", shot: "\(name)-hata-\(tr)")
                games.tap()
                Thread.sleep(forTimeInterval: 0.5)
                for t in taps {
                    let b = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", t)).firstMatch
                    try must(app, b, "\(name): \(t) yok", shot: "\(name)-hata-\(tr)", timeout: 5)
                    b.tap()
                    Thread.sleep(forTimeInterval: 0.5)
                }
                if name == "meydan-oku-hata" {
                    let field = app.textFields["Meydan okuma kodu"]
                    field.tap()
                    for ch in "ABCDEFGH" { field.typeText(String(ch)); Thread.sleep(forTimeInterval: 0.15) }
                    app.buttons["Kabul et"].tap()
                }
                if name.hasPrefix("oyun-sonucu") {
                    for _ in 0..<40 {
                        if app.buttons["Kapat"].exists { break }
                        let next = app.buttons.matching(NSPredicate(format: "label IN {'Sıradaki', 'Turu bitir'}")).firstMatch
                        if next.exists { next.tap() } else {
                            let key = app.buttons["Do tuşu"].firstMatch  // iPad klavyesinde iki Do tuşu var
                            if key.exists { key.tap() } else { app.buttons.allElementsBoundByIndex.last { $0.isEnabled && $0.isHittable }?.tap() }
                        }
                        Thread.sleep(forTimeInterval: 0.9)
                    }
                }
                Thread.sleep(forTimeInterval: 0.6)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Ritmi Tut (web "ritmi-tut", "ritmi-tut-ses-kapali"): Pratik'teki Ritmi Tut bağlantısından
    @MainActor
    func testRitmiTut() throws {
        continueAfterFailure = false
        for name in ["ritmi-tut", "ritmi-tut-ses-kapali"] {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
                let link = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Ritmi Tut'")).firstMatch
                for _ in 0..<6 where !(link.exists && link.isHittable) { app.swipeUp(velocity: .slow) }
                try must(app, link, "\(name): Ritmi Tut bağlantısı yok", shot: "\(name)-hata-\(tr)")
                link.tap()
                try must(app, app.buttons["Turdan çık"], "\(name): Ritmi Tut açılmadı", shot: "\(name)-hata-\(tr)", timeout: 5)
                Thread.sleep(forTimeInterval: 0.5)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Akor turu (web "akor"): Pratik'ten Akor bağlantısı
    @MainActor
    func testAkor() throws {
        continueAfterFailure = false
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            let app = try launch(theme: theme, scenario: "akor")
            XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
            let link = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Akor'")).firstMatch
            for _ in 0..<6 where !(link.exists && link.isHittable) { app.swipeUp(velocity: .slow) }
            link.tap()
            XCTAssertTrue(app.buttons["Turdan çık"].waitForExistence(timeout: 5), "akor turu açılmadı")
            Thread.sleep(forTimeInterval: 0.5)
            snap("akor-\(tr)")
            // İpucu (formül) kartın altındaki mesaj alanında; sonra şıklı soruysa cevap (revize-2 §2)
            app.buttons["İpucu"].firstMatch.tap()
            Thread.sleep(forTimeInterval: 0.4)
            snap("akor-ipucu-\(tr)")
            let option = app.buttons.matching(NSPredicate(format: "label CONTAINS 'majör' OR label CONTAINS 'minör'")).firstMatch
            if option.exists && option.isHittable {
                option.tap()
                app.buttons["Kontrol Et ✓"].firstMatch.tap()
                Thread.sleep(forTimeInterval: 0.5)
                snap("akor-cevap-\(tr)")
            }
            app.terminate()
        }
    }

    /// Telefon yan çevrilmiş turlar (kullanici-testi-revize.md madde 5): karma turda art arda dört soru (piyano
    /// sorusundan sonra şıklı sorular da yan düzende), ritim, kulak ve akor turu
    @MainActor
    func testYanTur() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom == .pad, "yan düzen telefonda denenir")
        continueAfterFailure = false
        defer { XCUIDevice.shared.orientation = .portrait }
        let topics: [(String, String, String)] = [("yan-ritim", "soru-ritim", "Ritim & Ölçü"), ("yan-kulak", "soru-kulak", "Kulak"), ("yan-akor", "akor", "Akor")]
        for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
            // Karma tur: "Devam et" / "Bugünün çalışması"; her soru cevaplanıp sıradakine geçilir
            XCUIDevice.shared.orientation = .portrait
            let app = try launch(theme: theme, scenario: "sonuc")
            XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Devam et' OR label BEGINSWITH 'Bugünün çalışması' OR label BEGINSWITH 'Bir tur daha'")).firstMatch.tap()
            try must(app, app.buttons["Turdan çık"], "yan-karma: tur açılmadı", shot: "yan-karma-hata-\(tr)", timeout: 5)
            XCUIDevice.shared.orientation = .landscapeLeft
            Thread.sleep(forTimeInterval: 1.0)
            for i in 1...4 {
                snap("yan-karma-\(i)-\(tr)")
                let key = app.buttons["Do tuşu"].firstMatch
                if key.exists { key.tap() } else { app.buttons.allElementsBoundByIndex.last { $0.isEnabled && $0.isHittable }?.tap() }
                Thread.sleep(forTimeInterval: 0.4)
                if i == 1 { snap("yan-karma-cevap-\(tr)") }
                let next = app.buttons.matching(NSPredicate(format: "label IN {'Sıradaki', 'Turu bitir'}")).firstMatch
                if next.exists && next.isHittable { next.tap() }
                Thread.sleep(forTimeInterval: 0.9)
            }
            app.terminate()
            for (name, scenario, topic) in topics {
                XCUIDevice.shared.orientation = .portrait
                Thread.sleep(forTimeInterval: 1.0)
                let app = try launch(theme: theme, scenario: scenario)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
                let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", topic)).firstMatch
                for _ in 0..<8 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
                card.tap()
                try must(app, app.buttons["Turdan çık"], "\(name): tur açılmadı", shot: "\(name)-hata-\(tr)", timeout: 5)
                XCUIDevice.shared.orientation = .landscapeLeft
                Thread.sleep(forTimeInterval: 1.0)
                snap("\(name)-\(tr)")
                app.terminate()
            }
        }
    }

    /// Tur sonucu ve kutlama: Pratik'te "Devam et" ile karma tur açılır, sonuna kadar oynanır (web turuBitir)
    @MainActor
    func testSonuc() throws { try resultShots(["sonuc", "kutlama"]) }

    /// Widget önerisi (widget.md): bugünkü hedefe 5 soru kalmış, seri sürüyor; tur bitince kutlama kapanır, sonuçta öneri
    /// kartı ve "Nasıl eklenir?" penceresi. Ayrı test: 10 dakika sınırı
    @MainActor
    func testWidgetOnerisi() throws { try resultShots(["widget-onerisi"]) }

    /// Widget'a dokunma (kilit-ekrani-widget.md): `solfado://today` bugünün turunu açar; tur açıkken yeniden dokununca
    /// tur yerinde kalır; turdan çıkınca Ana sayfa; eski `solfado://home` Ana sayfayı açar
    @MainActor
    func testWidgettenTur() throws {
        continueAfterFailure = false
        let today = URL(string: "solfado://today")!
        let app = try launch(theme: "dark", scenario: "sonuc")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        app.buttons["Profil"].tap()
        app.open(today)
        try must(app, app.buttons["Turdan çık"], "widget: tur açılmadı", shot: "widget-tur-hata", timeout: 5)
        Thread.sleep(forTimeInterval: 0.6)
        snap("widget-tur-koyu")
        app.open(today)
        Thread.sleep(forTimeInterval: 0.8)
        XCTAssertTrue(app.buttons["Turdan çık"].exists, "açık tur yerinde kalır")
        app.buttons["Turdan çık"].tap()
        try must(app, app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Devam et' OR label BEGINSWITH 'Bugünün çalışması' OR label BEGINSWITH 'Bir tur daha'")).firstMatch, "widget: çıkınca Ana sayfa yok", shot: "widget-cikis-hata", timeout: 5)
        app.buttons["Profil"].tap()
        app.open(URL(string: "solfado://home")!)
        try must(app, app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Devam et' OR label BEGINSWITH 'Bugünün çalışması' OR label BEGINSWITH 'Bir tur daha'")).firstMatch, "eski bağlantı: Ana sayfa yok", shot: "widget-home-hata", timeout: 5)
        XCTAssertFalse(app.buttons["Turdan çık"].exists, "eski bağlantı tur başlatmaz")
        app.terminate()
    }

    @MainActor
    private func resultShots(_ names: [String]) throws {
        continueAfterFailure = false
        for name in names {
            for (theme, tr) in [("dark", "koyu"), ("light", "acik")] {
                let app = try launch(theme: theme, scenario: name)
                XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10), "\(name): Pratik açılmadı")
                app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Devam et' OR label BEGINSWITH 'Bugünün çalışması' OR label BEGINSWITH 'Bir tur daha'")).firstMatch.tap()
                for _ in 0..<40 {
                    if app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Tur bitti'")).firstMatch.exists { break }
                    if app.otherElements["Kutlama"].exists || app.staticTexts["Harika iş!"].exists { break }
                    let next = app.buttons.matching(NSPredicate(format: "label IN {'Sıradaki', 'Turu bitir'}")).firstMatch
                    if next.exists { next.tap() } else {
                        let key = app.buttons["Do tuşu"].firstMatch  // iPad klavyesinde iki Do tuşu var
                        if key.exists { key.tap() } else { app.buttons.allElementsBoundByIndex.last { $0.isEnabled && $0.isHittable }?.tap() }
                    }
                    Thread.sleep(forTimeInterval: 0.9)
                }
                if name == "widget-onerisi" {
                    let close = app.buttons["Devam"].firstMatch
                    if close.waitForExistence(timeout: 3) { close.tap() }
                    try must(app, app.buttons["Nasıl eklenir?"].firstMatch, "widget önerisi yok", shot: "widget-onerisi-hata-\(tr)", timeout: 5)
                }
                Thread.sleep(forTimeInterval: 0.6)
                snap("\(name)-\(tr)")
                if name == "widget-onerisi" {
                    app.buttons["Nasıl eklenir?"].firstMatch.tap()
                    Thread.sleep(forTimeInterval: 0.8)
                    snap("widget-nasil-\(tr)")
                }
                app.terminate()
            }
        }
    }

    /// Klavyede "Do tuşu"na ya da son şıkka basarak yanlış (ya da doğru) cevaplanan ilk soruda durur
    @MainActor
    private func answerUntil(_ app: XCUIApplication, wrong: Bool) {
        for _ in 0..<10 {
            let key = app.buttons["Do tuşu"].firstMatch  // iPad klavyesinde iki Do tuşu var
            if key.exists { key.tap() } else { app.buttons.allElementsBoundByIndex.last { $0.isEnabled && $0.isHittable }?.tap() }
            Thread.sleep(forTimeInterval: 0.3)
            // Mesaj alanındaki kırmızı kutu: "Senin cevabın: Fa · Doğru cevap: Sol" (revize-2 §2)
            let isWrong = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Doğru cevap:'")).firstMatch.exists
            if isWrong == wrong { return }
            if isWrong { app.buttons.matching(NSPredicate(format: "label IN {'Sıradaki', 'Turu bitir'}")).firstMatch.tap() }
            Thread.sleep(forTimeInterval: 0.9)
        }
    }

    // MARK: Mağaza görselleri
    /// App Store görselleri (Ceren, 2 Aralık): koyu tema, 9 kare, sıra mağazadaki sıra. Soru ve oyunlarda doğru cevap test
    /// kancasıyla bulunur (TestScenario.answersKey). "magaza" (6,9 inç iPhone) ve "ipad" simülatörlerinde koşar.
    /// Turu doğru cevaplarla sonuna kadar oynar; kutlama açılırsa kapatır
    @MainActor
    private func playCorrect(_ app: XCUIApplication, until done: () -> Bool) {
        for _ in 0..<60 {
            if done() { return }
            if app.otherElements["Kutlama"].exists { app.buttons["Devam"].firstMatch.tap() }
            let right = app.buttons["dogru-cevap"].firstMatch
            if right.exists && right.isHittable { right.tap() }
            Thread.sleep(forTimeInterval: 1.0)
        }
    }

    /// Öğeye dokunur, `opened` gelmezse bir kez daha dener (büyük ekranda ilk dokunuş açılış sırasında kaybolabiliyor)
    @MainActor
    private func tapUntil(_ el: XCUIElement, _ opened: XCUIElement, timeout: Double = 4) {
        for _ in 0..<3 {
            if el.exists { el.tap() }
            if opened.waitForExistence(timeout: timeout) { return }
        }
    }

    /// Mağaza 1–3: ana sayfa, doğru cevaplı nota sorusu, tur sonucu (üç teste bölündü: 10 dakika sınırı)
    @MainActor
    func testMagaza() throws {
        continueAfterFailure = true

        // 1. Ana sayfa
        var app = try launch(theme: "dark", scenario: "pratik")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        Thread.sleep(forTimeInterval: 1.0)
        snap("magaza-1-ana-sayfa-koyu")
        app.terminate()

        // 2. Nota sorusu, doğru cevap ("Doğru! Bu nota …")
        app = try launch(theme: "dark", scenario: "soru-nota", answers: true)
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        let card = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Sol Anahtarı'")).firstMatch
        for _ in 0..<6 where !(card.exists && card.isHittable) { app.swipeUp(velocity: .slow) }
        Thread.sleep(forTimeInterval: 1.0)
        tapUntil(card, app.buttons["Turdan çık"])
        try must(app, app.buttons["dogru-cevap"].firstMatch, "doğru tuş yok", shot: "magaza-2-hata", timeout: 5)
        Thread.sleep(forTimeInterval: 0.6)
        app.buttons["dogru-cevap"].firstMatch.tap()
        // Doğru satırı 0,25 sn'de belirir, 0,7 sn sonra sıradaki soru: arada çekilir
        Thread.sleep(forTimeInterval: 0.35)
        snap("magaza-2-soru-koyu")
        app.terminate()

        // 3. Tur sonucu, hepsi doğru
        app = try launch(theme: "dark", scenario: "sonuc", answers: true)
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Devam et' OR label BEGINSWITH 'Bugünün çalışması' OR label BEGINSWITH 'Bir tur daha'")).firstMatch.tap()
        playCorrect(app) { app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Tur bitti'")).firstMatch.exists }
        if app.buttons["Devam"].waitForExistence(timeout: 2) { app.buttons["Devam"].firstMatch.tap() }
        Thread.sleep(forTimeInterval: 1.2)
        snap("magaza-3-sonuc-koyu")
        app.terminate()
    }

    /// Mağaza 4–6: Öğren dersi, İlerleme, Ritmi Tut
    @MainActor
    func testMagaza2() throws {
        continueAfterFailure = true
        var app: XCUIApplication

        // 4. Öğren: Sol anahtarı notaları dersi
        app = try launch(theme: "dark", scenario: "ders-notes-treble")
        XCTAssertTrue(app.buttons["Öğren"].waitForExistence(timeout: 10))
        tapTab(app, "Öğren")
        let lesson = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Sol anahtarı notaları'")).firstMatch
        if lesson.waitForExistence(timeout: 5) {
            for _ in 0..<8 where !lesson.isHittable { app.swipeUp() }
            lesson.tap()
        }
        Thread.sleep(forTimeInterval: 0.8)
        snap("magaza-4-ogren-koyu")
        app.terminate()

        // 5. İlerleme
        app = try launch(theme: "dark", scenario: "ilerleme")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        tapTab(app, "İlerleme")
        Thread.sleep(forTimeInterval: 1.0)
        snap("magaza-5-ilerleme-koyu")
        app.terminate()

        // 6. Ritmi Tut
        app = try launch(theme: "dark", scenario: "ritmi-tut")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        let rhythm = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Ritmi Tut'")).firstMatch
        for _ in 0..<6 where !(rhythm.exists && rhythm.isHittable) { app.swipeUp(velocity: .slow) }
        tapUntil(rhythm, app.buttons["Turdan çık"])
        Thread.sleep(forTimeInterval: 0.8)
        snap("magaza-6-ritmi-tut-koyu")
        app.terminate()
    }

    /// Mağaza 7–9: meydan okuma sonucu, akor düellosu, öğretmen kodu
    @MainActor
    func testMagaza3() throws {
        continueAfterFailure = true
        var app: XCUIApplication

        // 7. Arkadaşına meydan oku: kodla oyun, hepsi doğru, sonuç
        app = try launch(theme: "dark", scenario: "oyun-sonucu-kod", answers: true)
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        let games = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Oyunlar'")).firstMatch
        for _ in 0..<8 where !(games.exists && games.isHittable) { app.swipeUp() }
        games.tap()
        Thread.sleep(forTimeInterval: 0.5)
        for t in ["Arkadaşına meydan oku", "Başla"] {
            let b = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", t)).firstMatch
            if b.waitForExistence(timeout: 5) { b.tap() }
            Thread.sleep(forTimeInterval: 0.5)
        }
        playCorrect(app) { app.buttons["Kapat"].exists }
        Thread.sleep(forTimeInterval: 1.0)
        snap("magaza-7-meydan-oku-koyu")
        app.terminate()

        // 8. Akor düellosu: iki oyuncu, ekran ikiye bölünmüş
        app = try launch(theme: "dark", scenario: "duello-oyun")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        let duelGames = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Oyunlar'")).firstMatch
        for _ in 0..<8 where !(duelGames.exists && duelGames.isHittable) { app.swipeUp() }
        duelGames.tap()
        Thread.sleep(forTimeInterval: 0.5)
        for t in ["Akor düellosu", "Başlayalım"] {
            let b = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", t)).firstMatch
            if b.waitForExistence(timeout: 5) { b.tap() }
            Thread.sleep(forTimeInterval: 0.6)
        }
        Thread.sleep(forTimeInterval: 0.6)
        snap("magaza-8-duello-koyu")
        app.terminate()

        // 9. Öğretmen kodu (Profil'deki karttan)
        app = try launch(theme: "dark", scenario: "ogretmen-kodu")
        XCTAssertTrue(app.buttons["Profil"].waitForExistence(timeout: 10))
        tapTab(app, "Profil")
        Thread.sleep(forTimeInterval: 0.5)
        let teacher = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Öğretmen kodu'")).firstMatch
        for _ in 0..<6 where !(teacher.exists && teacher.isHittable) { app.swipeUp() }
        teacher.tap()
        Thread.sleep(forTimeInterval: 0.8)
        snap("magaza-9-ogretmen-kodu-koyu")
        app.terminate()
    }
}
