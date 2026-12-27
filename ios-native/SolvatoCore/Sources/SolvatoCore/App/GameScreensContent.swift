// Oyunlar ekranlarının yazıları: liste, günün meydan okuması, arkadaşına meydan oku ve oyun sonucu (günlük / yeni kod /
// karşılaştırma). Web src/screens/GamesScreen.tsx, GameResultScreen.tsx, gameShared.ts. Altın tablo
// oyun-ekranlari.json ile web'le aynı; ekranlar Solvato/Screens/GamesScreen.swift.
import Foundation

public enum GameScreens {
    public static let invalidCode = "Kod geçersiz. 8 karakteri kontrol et."

    /// Aynı kod aynı telefonda bir kez oynanır (AppModel.acceptChallenge)
    public static let alreadyPlayed = "Bu meydan okumayı zaten oynadın."

    /// Listedeki günün meydan okuması satırı
    public static func dailySub(_ today: DailyInfo) -> String { "Herkese aynı \(Games.length) soru · bugün \(today.category.label)" }
    public static func dailyStatus(_ played: DailyRecord?) -> String {
        played.map { "Bugün oynandı · \($0.correct)/\(Games.length)" } ?? "Bugün henüz oynanmadı"
    }

    /// Paylaşılan oyun mesajlarının ortak kalıbı (Ceren, 27 Aralık: üçü tutarlı): başlık, sonuç, renkli kareler
    static func shareText(title: String, category: GameCategory, correct: Int, sec: Int, marks: String) -> String {
        "🎹 Solfado · \(title)\n\(category.label) · \(correct)/\(Games.length) · \(Games.formatSeconds(sec))\n\(marks)"
    }

    public static func dailyShareText(no: Int, category: GameCategory, correct: Int, sec: Int, marks: String) -> String {
        shareText(title: "Günün meydan okuması #\(no)", category: category, correct: correct, sec: sec, marks: marks)
    }

    /// Bugün oynandıysa sonucun altında: üst üste kaç gündür oynandığı (2 ve üstü)
    public static func dailyStreakNote(streak: Int) -> String? {
        streak > 1 ? "\(streak) gündür üst üste oynuyorsun." : nil
    }

    /// Bugün oynandıysa "Sonucu paylaş"ın altında (günde bir kez; gece yarısı yenisi açılır)
    public static let dailyNext = "Yeni meydan okuma yarın"

    public static let dailyIntro =
        "Herkes bugün aynı \(Games.length) soruyu çözüyor. Günde bir kez oynanır. Bitince sonucunu arkadaşlarına gönder, kim daha iyi yapmış görün."

    /// Meydan okuma kodu kutusu: büyük harf, en çok 9 karakter
    /// Meydan okuma kodu kutusu: büyük harf, 8 karakter, dördüncüden sonra tire kendiliğinden (R31)
    public static func sanitizeCode(_ s: String) -> String { formatCodeInput(s, length: 8, split: 4) }

    /// "Kodu yapıştır": panodaki metinden meydan okuma kodu (R30)
    public static func pastedCode(_ s: String) -> String { codeFromPaste(s, length: 8, split: 4) }

    /// Ekran yazıları sırasıyla (altın tablo karşılaştırması için)
    public static func listTexts(today: DailyInfo, played: DailyRecord?) -> [String] {
        ["Oyunlar", "Bir oyun seç.", "Günün meydan okuması", dailySub(today), dailyStatus(played), "›", "Arkadaşına meydan oku",
         "Oyna, kodu gönder; o da aynı soruları çözsün. Sana kod geldiyse buradan gir.", "›", "Akor düellosu",
         "İki kişi, tek telefon: akoru ilk bilen kazanır", "›"]
    }

    public static func dailyTexts(today: DailyInfo, played: DailyRecord?, streak: Int) -> [String] {
        var t = ["Günün meydan okuması", "Bugün · #\(today.number)", today.category.label]
        if let p = played {
            t += ["\(p.correct)/\(Games.length)", Games.formatSeconds(p.sec), p.marks]
            if let note = dailyStreakNote(streak: streak) { t.append(note) }
            t += ["Sonucu paylaş", dailyNext]
        } else {
            t += [dailyIntro, "Oyna"]
        }
        return t
    }

    public static func challengeTexts(level: Int) -> [String] {
        ["Arkadaşına meydan oku", "Yeni meydan okuma", "Konuyu seç, \(Games.length) soruyu çöz. Sonunda arkadaşına göndereceğin bir kod çıkar."]
            + GameCategory.allCases.map(\.label)
            + ["Sorular senin seviyende gelir (\(QuestionLevel.label(level))).", "Başla", "Sana kod mu geldi?",
               "Arkadaşının gönderdiği 8 karakterlik kodu yaz; aynı soruları çöz, sonuçları karşılaştır.", "Kabul et"]
    }
}

/// Oyun sonucu ekranının içeriği (web GameResultScreen)
public struct GameResultContent: Sendable {
    public enum Kind: Sendable { case daily, newChallenge(code: String), compare(opponent: Challenge, win: Bool?) }
    public enum Badge: Sendable { case calendar, users, trophy }

    public let kind: Kind
    public let correct: Int
    public let sec: Int
    public let marks: [Bool]
    public let title: String
    public let categoryLabel: String
    public let badge: Badge
    public let badgeColor: PaletteColor
    public let shareLabel: String
    public let shareText: String
    /// Paylaşım metninin son satırı (meydan-okuma-baglantisi.md): günlükte `…/g`, yeni kodda `…/m/KOD`,
    /// karşılaştırmada rövanş için `…/m/`
    public let shareLink: String?
    /// Paylaşım menüsünde "Kopyala"nın aldığı metin: yeni meydan okumada yalnız kod; yoksa metnin tamamı kopyalanır
    public var shareCopy: String? {
        if case let .newChallenge(code) = kind { return code }
        return nil
    }
    public let dailyStreak: Int

    public init(ctx: GameContext, results: [RoundAnswer], name: String, dailyStreak: Int) {
        let sum = Games.summarize(results.map { ($0.correct, $0.timeMs) })
        correct = sum.correct
        sec = sum.sec
        marks = results.map(\.correct)
        self.dailyStreak = dailyStreak
        categoryLabel = ctx.category.label
        let n = Games.length
        let fmt = Games.formatSeconds
        switch ctx {
        case let .daily(_, category, _, no):
            kind = .daily
            badge = .calendar
            badgeColor = .green500
            title = "Günün meydan okuması #\(no)"
            shareLabel = "Sonucu paylaş"
            shareText = GameScreens.dailyShareText(no: no, category: category, correct: sum.correct, sec: sum.sec, marks: sum.marks)
            shareLink = ChallengeLink.dailyURL
        case let .challenge(category, level, seed, nil):
            let code = ChallengeCode.encode(Challenge(category: category, level: level, seed: seed, correct: sum.correct, sec: sum.sec))
            kind = .newChallenge(code: code)
            badge = .users
            badgeColor = .violet500
            title = "Meydan okuman hazır"
            shareLabel = "Kodu gönder"
            shareLink = ChallengeLink.url(code: code)
            let who = name.trimmingCharacters(in: .whitespacesAndNewlines)
            // Kod en üstte, tek başına (R30)
            shareText = "\(code)\n\n"
                + GameScreens.shareText(
                    title: "\(who.isEmpty ? "Bir arkadaşın" : who) sana meydan okuyor!", category: category, correct: sum.correct,
                    sec: sum.sec, marks: sum.marks)
                + "\nGeçebilir misin? Bağlantıya dokun ya da kodu Oyunlar'a yapıştır."
        case let .challenge(category, _, _, o?):
            // Önce doğru sayısı, eşitse süre; ikisi de eşitse berabere
            let win: Bool? = sum.correct != o.correct ? sum.correct > o.correct : sum.sec != o.sec ? sum.sec < o.sec : nil
            kind = .compare(opponent: o, win: win)
            if win == false {
                badge = .users
                badgeColor = .amber500
            } else {
                badge = .trophy
                badgeColor = win == true ? .amber400 : .violet500
            }
            title = win == nil ? "Berabere!" : win! ? "Kazandın!" : "Bu sefer o kazandı"
            shareLabel = "Sonucu gönder"
            shareLink = ChallengeLink.rematchURL
            let theirs = "\(o.correct)/\(n) · \(fmt(o.sec))"
            let line =
                switch win {
                case nil: "Berabere kaldık, sen de aynısını yapmıştın 🤝"
                case true?: "Seni geçtim! Sen: \(theirs) 😎"
                case false?: "Sen kazandın: \(theirs). Rövanş istiyorum!"
                }
            shareText =
                GameScreens.shareText(
                    title: "Meydan okuma sonucu", category: category, correct: sum.correct, sec: sum.sec, marks: sum.marks) + "\n" + line
        }
    }

    public static let dailyNote = "Arkadaşların da bugün aynı soruları çözüyor. Sonucunu gönder, kim daha iyi yapmış görün."
    public static let tieBreakNote = "Doğru sayısı eşit, hızlı olan kazandı."

    /// "Doğru sayısı eşit, hızlı olan kazandı." görünsün mü
    public var showsTieBreak: Bool {
        if case let .compare(o, win) = kind { return win != nil && correct == o.correct }
        return false
    }

    /// Ekrandaki yazılar sırasıyla (halka içindeki sayılar hariç; altın tablo karşılaştırması için)
    public var texts: [String] {
        var t = [title, categoryLabel]
        switch kind {
        case .daily:
            t += [Games.formatSeconds(sec), "Süre", "\(dailyStreak) gün", "Seri", Self.dailyNote]
        case let .newChallenge(code):
            t += ["Meydan okuma kodu", code, "\(Games.formatSeconds(sec)) · arkadaşın aynı soruları çözecek"]
        case let .compare(o, _):
            t += ["Sen", Games.formatSeconds(sec), "Arkadaşın", Games.formatSeconds(o.sec)]
            if showsTieBreak { t.append(Self.tieBreakNote) }
        }
        t.append(shareLabel)
        if case .compare = kind { t.append("Sen de ona meydan oku") }
        return t + ["Kapat"]
    }
}
