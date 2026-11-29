// Tanıtımın adım sırası, geri/ileri kuralları ve giriş metinleri (docs/ozellikler/tanitim.md, kullanici-testi-revize.md
// madde 2). Ekran Solvato/Screens/OnboardingScreen.swift. Altı adım: giriş + ad → Do → Sol → öğretmen sorusu → Ayarların
// (anahtar, seviye, hedef, hatırlatma) → hazırsın. "Ben öğretmenim" seçilirse öğretmen sorusundan sonra tanıtım biter
// ve öğretmen kodu ekranı (öğrenci kodu hazırlama) açılır. Hesap açıkken (AccountConfig.enabled, hesap.md) Ayarların'dan
// sonra "İlerlemen kaybolmasın" adımı (`account`) gelir; kapalıyken bu adım hiç yok.
import Foundation

public enum OnboardingStep: Int, CaseIterable, Sendable {
    case intro, try1, try2, teacher, setup, account, done
}

public enum OnboardingFlow {
    /// Tanıtımın adımları (adım noktaları); hesap kapalıysa hesap adımı yok
    public static func steps(accounts: Bool) -> [OnboardingStep] {
        OnboardingStep.allCases.filter { accounts || $0 != .account }
    }

    /// Sonraki adım; nil ise tanıtım biter (öğretmen yolu: soru cevaplandı, rol öğretmen)
    public static func next(after step: OnboardingStep, role: TeacherRole, accounts: Bool = false) -> OnboardingStep? {
        if step == .teacher && role == .teacher { return nil }
        let list = steps(accounts: accounts)
        return list.firstIndex(of: step).flatMap { $0 + 1 < list.count ? list[$0 + 1] : nil }
    }

    /// Geri oku: bir önceki adım (ilk adımda yerinde kalır)
    public static func back(from step: OnboardingStep, accounts: Bool = false) -> OnboardingStep {
        let list = steps(accounts: accounts)
        return list.firstIndex(of: step).map { list[max(0, $0 - 1)] } ?? .intro
    }

    /// Geri oku görünür mü (ilk adımda yeri boş kalır)
    public static func showsBack(_ step: OnboardingStep) -> Bool { step != .intro }

    /// Giriş başlığı
    public static let introTitle = "Her gün birkaç dakikayla nota okumak kolaylaşsın."
    /// Girişteki simgeli listenin satırları (simge ekranda; ad)
    public static let features = ["Nota okuma", "Ritim", "Akor", "Kulak"]
    /// Liste VoiceOver'da tek öğe
    public static let featuresLabel = "Nota okuma, ritim, akor ve kulak çalışmaları"
    /// Denemede doğru tuştan sonra sonraki adıma geçmeden önceki bekleme (sn)
    public static let autoAdvanceDelay = 1.0

    /// Öğretmen sorusunda işaretli seçenek: daha önce cevaplandıysa o, değilse "Evet, öğretmenim var"
    public static func initialRole(_ s: Settings) -> TeacherRole { s.teacherRole == .unset ? .student : s.teacherRole }

    /// Öğretmen sorusunun seçenekleri (sırasıyla)
    public static let roles: [(role: TeacherRole, title: String, sub: String)] = [
        (.student, "Evet, öğretmenim var", "Öğretmeninle birlikte çalışıyorsun"),
        (.solo, "Hayır, kendi kendime", "Anahtar ve seviyeyi birlikte seçelim"),
        (.teacher, "Ben öğretmenim", "Öğrencilerim için kullanacağım"),
    ]
}
