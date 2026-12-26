// Ayarlar › Yardım ve destek ekranının metinleri: kısa sık sorulan sorular (kullanici-testi-revize.md madde 10). Ekran
// Solvato/Screens/HelpScreen.swift. Cevaplardaki kurallar uygulamanın kendi kurallarıyla aynı (testli): seri günlük hedefle
// artar, seviye son 50 soruda %80 doğruyla açılır, veriler telefonda ya da kullanıcının kendi hesabında.
import Foundation

public struct HelpItem: Equatable, Sendable {
    public let question: String
    public let answer: String
}

public enum HelpContent {
    public static let title = "Yardım ve destek"

    // MARK: Bize yaz (e-posta uygulamasını açar)
    public static let contactTitle = SupportContent.title
    public static let contactNote = SupportContent.intro

    public static let items: [HelpItem] = [
        HelpItem(
            question: "Günlük hedef ve seri nasıl işler?",
            answer:
                "Günlük hedefin, bir günde çözmek istediğin soru sayısı (10, 20 ya da 30). Hedefini tamamladığın her gün serin 1 artar; bir gün atlarsan seri yeniden başlar. Hedefini Ayarlar › Günlük hedef'ten değiştirebilirsin."
        ),
        HelpItem(
            question: "Seviyem nasıl yükselir?",
            answer:
                "Üç seviye var: Başlangıç, Orta ve İleri. Bulunduğun seviyede son \(Progress.levelNeed) sorunun en az %\(Int(Progress.levelAcc * 100))'ini doğru cevaplayınca bir üst seviye açılır. Seviyeni Ayarlar › Seviye'den kendin de seçebilirsin. Kazandığın XP ise ünvanını yükseltir."
        ),
        HelpItem(
            question: "Öğretmen kodu nedir, nasıl kullanılır?",
            answer:
                "Öğretmenin senin için konuları, seviyeyi, günlük hedefi ve notaları seçip bir kod hazırlar. Kodu Profil › Öğretmen kodu bölümüne yapıştırınca çalışman öğretmeninin seçtiği gibi ayarlanır. Öğretmensen aynı bölümden öğrencin için kod hazırlayabilirsin."
        ),
        HelpItem(
            question: "Haftalık raporu öğretmenime nasıl gönderirim?",
            answer:
                "Profil'in altındaki \"Haftalık raporu öğretmenine gönder\" düğmesine dokun (İlerleme'nin sağ üstündeki paylaş düğmesi de aynı raporu açar). Açılan menüden WhatsApp, Mesajlar ya da Mail'i seçip öğretmenine gönder."
        ),
        HelpItem(
            question: "Ana ekrana widget nasıl eklenir?",
            answer:
                "Ana ekranda boş bir yere basılı tut, sol üstteki \"Düzenle\"ye, sonra \"Widget ekle\"ye dokun. Listeden \"Solfado\"yu seç ve küçük ya da orta boyu ekle. Widget bugünkü hedefini, serini ve bu haftayı gösterir; akşam hedefin eksikse seni uyarır."
        ),
        HelpItem(
            question: "Ses gelmiyor, ne yapmalıyım?",
            answer:
                "Ayarlar › Ses açık mı, bak. Solfado telefonun sessiz anahtarı açıkken de çalar; ses yine gelmiyorsa telefonun ses düzeyini yükselt."
        ),
        HelpItem(
            question: "Verilerim nerede, silinir mi?",
            answer:
                "Misafirken ilerlemen ve ayarların yalnız bu telefonda saklanır; uygulamayı silersen onlar da silinir. Hesap açarsan kendi Google hesabında ya da iCloud'unda saklanır, biz göremeyiz. Hepsini silmek için Ayarlar › Hesap › Hesabı sil; baştan başlamak için Ayarlar › İlerlemeyi sıfırla."
        ),
    ]
}
