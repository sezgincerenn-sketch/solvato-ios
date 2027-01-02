# Solfado (kod adı Solvato)

Piyano öğrencileri için nota okuma, ritim, akor ve müzik terimleri pratiği. iPhone ve iPad uygulaması: **Swift +
SwiftUI** (`ios-native/`), yalnız Apple çatıları, üçüncü taraf kod yok. İlerleme telefonda; isteğe bağlı hesapla
kullanıcının kendi Google Drive'ında ya da iCloud'unda (aşağıda "Hesap"). Kimliksiz kullanım verisi Ayarlar'dan kapatılabilir (aşağıda "Kullanım verisi").

Uygulama 21–27 Kasım 2026'da React + Capacitor sürümünden birebir native'e taşındı (`docs/PLAN.md` Paket 0,
`docs/ozellikler/native-ios.md`). React kodu main'den silindi; son hâli **`web-arsiv`** dalında (Android işi başlayınca
oradan alınır; `solvato-android` dondurulmuş eski kopya). Kodda geçen "web `src/...`" ve `scripts/altin.mjs` gibi adlar o
dalda. Analitik sunucusu ve admin paneli `solvato-admin` reposunda (1.1).

Ürün kararları ve yol haritası: `docs/URUN.md`. Claude Code ile çalışma kuralları: `CLAUDE.md`,
çalışma sistemi (beceriler, kancalar, iş akışı): `docs/CALISMA-SISTEMI.md`.

## Ritmi Tut (ritim oyunu)

- Ekran `Solvato/Screens/RhythmTapScreen.swift`; ritimler ve puanlama `SolvatoCore/Logic/RhythmTap.swift`, akış
  `App/RhythmTapRound.swift`. Giriş: ana sayfada Ritim & Ölçü kartının altı. Tur 6 ritim; sonuç ortak tur sonucu ekranında.
- Her ritim tek ölçü 4/4, Notation dilinde yazılır; dokunulacak anlar aynı metinden hesaplanır (çizilen = ölçülen).
  Seviyeler: Başlangıç dörtlük/ikilik/sekizlik çifti; Orta + onaltılıklar ve noktalı dörtlük; İleri + noktalı
  sekizlik–onaltılık, senkop. Tempo 76/66/72. Yeni ritim eklerken toplam 4 vuruş olmalı.
- Zamanlama: metronom tıkları ve dinlerken notalar ses saatine (`Sound.now`) önceden zamanlanır, dokunuş aynı saatle
  ölçülür ve çıkış gecikmesi düşülür. Pencere: tam ±90 ms (başlangıçta ±110), yakın ±180 ms (±200). Dokunma alanı her
  parmağı ayrı sayar (`UI/TouchDownPad.swift`); VoiceOver açıkken de doğrudan dokunulur. %70 ve üstü "geçti".
- Gerçek telefonda test edilmeli: dokunuş gecikmesi cihaza göre değişir (kapalı test, `docs/KAPALI-TEST.md`).

## Marka

- Ad: **Solfado** (28 Kasım'dan beri; önce Solvato). Yazıda "Solf" kalın, "ado" mor (`UI/Logo.swift`). Kod, klasör,
  depo ve kayıt adları `Solvato` kalır; kullanıcıya görünen metinde eski ad olmadığını `AppNameTests` tarar.
- Logo: piyano tuşları; üçüncü (sarı) tuşta anahtar deliği. Aynı geometri açılış animasyonunda (`SplashScreen.swift`).
- Maskot: **Solfie** (sekizlik nota, amber bayrak), `UI/Solfie.swift`; `SolfieSays` konuşma balonuyla. Pozlar: `idle`,
  `wave`, `cheer`. Az görünür: tanıtım, tur sonucu, kutlama.
- Uygulama kimliği: `com.solvato.app`.
- Eski ad Notalık'tı. Depolama anahtarları **bilerek değiştirilmedi**: `pianote_settings_v1`, `notausta_stats_v1`,
  `notalik_rotate_hint_v1`, `notalik-daily` vb. Yeni anahtar `solvato_` önekiyle; eskileri yeniden adlandırmayın.

## Hızlı başlangıç

```bash
cd ios-native/SolvatoCore && swift test     # çekirdek testleri (Linux'ta da koşar)
python3 scripts/native-guvenlik.py          # güvenlik taraması
npm install && npx prettier --write docs/x.md   # dokümanları biçimle (tek npm bağımlılığı Prettier)
node scripts/site.mjs                       # gizlilik/destek sitesi → site/dist (GitHub Pages yayınlar: site.yml)
```

Arayüz (SwiftUI) Mac gerektirir; Mac yok, GitHub Actions'ın Mac sunucusunda derlenir:

- **`native-ekranlar.yml`** (`main`e `ios-native/` gönderilince): uygulamayı derler, `ios-native/ui-testleri.txt`'te
  seçilen UI testlerini iPhone / küçük iPhone / iPad simülatöründe koşar (`scripts/native-ui-testleri.sh`). Küçültülmüş
  görüntüler, hata özetleri, `performans.md` tablosu ve erişilebilirlik denetimi **`ekranlar` dalında**; tam boy PNG'ler
  koşunun Artifacts bölümünde. Ayrı bir Linux işi güvenlik taramasını yapar.
- **`cekirdek-testleri.yml`**: her gönderimde Linux'ta `swift test`.
- **`testflight.yml`** (elle: Actions › TestFlight › Run workflow, ya da Claude başlatır): imzalar ve TestFlight'a yükler;
  build 2000 + koşu numarası; özette uygulama boyutu. Sırlar ve kurulum: `docs/IOS-TEST-REHBERI.md` Bölüm B2.
- Ses oturumu `.playback` + `.mixWithOthers`: sessiz düğme açıkken de ses çalar, arkadaki müzik durmaz.

## Uygulamanın yapısı

Uygulama `ios-native/` klasöründe:

```
ios-native/
  project.yml          Xcode projesinin tanımı (XcodeGen); .xcodeproj repoda yok, derlemede üretilir
  SolvatoCore/         arayüzden bağımsız Swift paketi (Linux'ta da derlenir): tasarım değerleri, tema tercihi;
                       Logic/ (soru bankası, seviye, ünvan, yıldız, seri, tur sonu, öğretmen ve meydan okuma kodu,
                       oyunlar, soru seçimi, kulak soruları, akorlar ve akor turu, Ritmi Tut puanlama, haftalık rapor, kalıcı depolama), Resources/soru-bankasi.json. Testler: `swift test`
                       Audio/Synth.swift (bütün sesler kodla: Sounds, web utils/audio.ts ile aynı dalga ve zarf; SynthMixer: örnek
                       doğruluğunda zamanlama ve ses saati),
                       Notation/ (nota çizimi yerleşimi: Notation dili, portesi, akor ve hedef portesi → çizim listesi;
                       Piano: klavye tuşları, durumları, renkleri; Diagrams: Çalışma'daki şema klavye), App/ (ScreenStack: gezinme kuralları;
                       AppModel: uygulama durumu ve tur akışı, web App.tsx; ScrollMemory: geri dönünce kaydırma konumu; HomeContent, QuizRound, ResultContent, TeacherFlow, StudyContent (dersler, terimler, arama), ChordStudyContent (akor kartları), NoteStudyContent (nota ve ezber dersleri), GameScreensContent (oyunlar), DuelGame (akor düellosu), RhythmTapRound (Ritmi Tut akışı): ekran içerikleri;
                       Legal: Gizlilik/Lisanslar metinleri, Resources/hukuk.json (tek kaynak, site de okur);
                       TestScenario: UI test senaryosu, bellekte depo),
                       Resources/smufl.json (Bravura sembol yolları, web'le aynı)
  Solvato/             SwiftUI uygulaması: Design/ (renk → Color, yazı tipleri, CSS gradyanı), UI/ (web src/ui ile
                       aynı adlarla: AppButton, AppCard, Icon, Logo, Chip, Segmented, ChoiceCard, IconBadge, Stars,
                       StatTile, StatPill, ScoreRing; Shell.swift: Avatar, BackButton (tanıtım), Toast, PlayChip,
                       TopicLink, ExitConfirm (çerçevesi DialogCard, düğmesi DialogButton), WhatsNewDialog ("Solfado'da yenilikler", `yenilikler.md`), RoundCloseButton, NavTab, TabletColumn; SystemTabs (Apple sekme çubuğu); NavigationBarStyle (Apple gezinme çubuğu: Outfit başlıklar, tema renkleri); PercentRing.swift: yüzde halkası, GoalBar; FlowLayout; CodeField (kod girişi); SVG yolları Vector.swift ile çizilir), Notation/ (DrawingView: çizim listesini
                       Canvas'a çizer; NotationView, MusicalStaffView, ChordStaffView, GoalStaffView, ClefIconView; PianoViews: QuizPianoView,
                       MultiPianoView), Screens/, Audio.swift (AVAudioEngine çıkışı `Sound`, ses saati, titreşim `Haptics`),
                       UI/Motion.swift (sallanma, nabız, kayarak/büyüyerek belirme, seri alevi, nota zıplaması, "yan çevir" ipucu),
                       UI/ScrollMemoryProbe.swift (`.remembersScroll`: kaydırma alanının konumunu bildirir ve geri yükler),
                       Resources/Fonts (Outfit, JetBrains Mono TTF), PrivacyInfo.xcprivacy
  SolvatoUITests/      ekran görüntüsü testleri (ScreenshotTests), büyük yazı / iPad / erişilebilirlik denetimi
                       (AccessibilityTests), performans ölçümleri (PerformanceTests); ortak yardımcılar UITestSupport
```

- **Erişilebilirlik ve iPad (0.8, `docs/ozellikler/erisilebilirlik-ipad.md`):** yazılar telefonun yazı boyutuyla
  büyür (`Font.ui` ölçeklenir, büyümemesi gerekenler `Font.uiFixed`; sınır `AppTypeSize`: uygulama xxxLarge, turlar
  xxLarge). VoiceOver metinleri `SolvatoCore/App/AccessibilityText.swift`'te (testli; soru portesinde nota adı yok),
  duyurular `UI/Accessibility.swift` (`Announce`). iPad'de düzen pencere genişliğine bakar (Split View / Stage Manager).
  Her `ios-native` gönderiminde: `scripts/native-guvenlik.py` (ağ API'si, dış adres, bağımlılık, gizlilik bildirimi; kaynak
  ve derlenmiş paket), iPhone'da `PerformanceTests` → `ekranlar` dalında `performans.md` (sınır aşılırsa iş kırmızı),
  `AccessibilityTests` seçilirse büyük yazı, iPad dört yön ve otomatik erişilebilirlik denetimi (`denetim-<cihaz>.txt`).
  `ui-testleri.txt`'te `Sınıf/test` biçimi de olur.
- Kalıcı veriler web'le aynı anahtar adlarıyla Application Support/Solvato altında dosya (`Persistence.swift`; veri
  korumalı, son ders yedek dışı). UI testleri `-UITestTheme dark|light` ile temayı zorlar.
- Uygulama Pratik ile açılır (`AppRoot.swift`). Tasarım sistemi önizlemesi yalnız `-UITestDesignSystem` ile. UI testleri
  `SolvatoUITests/senaryolar.json` senaryolarını ortam değişkeniyle verir, uygulama o veriyle bellekte ve sabit tarihle
  açılır; görüntü adları `<senaryo>-<cihaz>-<koyu|acik>`.
- **Gezinme revizesi (yalnız native, `docs/ozellikler/gezinme.md`):** dört sekme Ana sayfa · İlerleme · Öğren · Profil
  (Profil sekme oldu; öğretmen kodu kartı Profil'de). `ana-sayfa.json` ve `ilerleme.json` altın
  tabloları bu revizeye göre.
- **Gezinme çubuğu (yalnız native, `docs/ozellikler/gezinme-cubugu.md`):** her sekme Apple'ın gezinme yığını
  (`NavigationStack`, `AppRoot`): İlerleme, Öğren, Profil'de büyük başlık (kaydırınca küçülüp ortaya geçer), alt
  ekranlarda "‹ Profil" gibi geri düğmesi ve ortada küçük başlık; iOS 26'da Liquid Glass. Yol `ScreenStack.navPath`'ten,
  sistemin geri düğmesi/hareketi `AppModel.back`'i çağırır. Turlar ve tur sonucu (`AppView.isFullScreen`) sekmelerin
  üstünde tam ekran katman; kendi kenardan kaydırmaları sürer. Başlık yazı tipi UIKit görünüm vekiliyle
  (`UI/NavigationBarStyle`). İlerleme'de haftalık rapor sağ üstteki paylaş simgesinden; Profil'de "Tüm ilerleme" yok.
  Ana sayfa ipuçlarının hedef konumları yığının dışına `coachFrames` ile taşınır.
- **Tanıtım revizesi (yalnız native, `docs/ozellikler/tanitim.md`):** tanıtım giriş ekranıyla açılır, geri oku var,
  denemelerden sonra öğretmen sorusu (`teacherRole`: student / self / teacher). Adım sırası `SolvatoCore` `OnboardingFlow`;
  "Ben öğretmenim" seçilince tanıtım biter ve öğretmen kodu ekranı yalnız hazırlama bölümüyle açılır. Öğretmen kodu
  ekranının bölümü role göre (`TeacherSection`). Hatırlatma saati her yerde aynı saat satırı (`UI/TimeField.swift`, saat
  çarkı); yeni ayar `reminderMinute` (0–59). Ayarlar'daki alt yazı Türkçe eke uyar: "Her gün 07:45'te", "19:00'da".
- **Revizeler (yalnız native, 26 Kasım; `docs/ozellikler/tasarim-revize.md`):** tur noktaları doğru/yanlış renginde
  (R2, `RoundDots` → `UI/RoundDotsView`); turların sol üstünde hep çarpı (R16, `RoundCloseButton`); turlarda da kenardan
  kaydırınca ekran kayar, bırakınca çıkış onayı (R34, `AppRoot`); Ritmi Tut'ta güçlü titreşim (R22, `Haptics.beat`);
  kod kutusunda tire kendiliğinden (R31, `formatCodeInput`) ve "Kodu yapıştır" (R30, `codeFromPaste`: mesajın tamamından
  kodu bulur); paylaşım mesajlarında kod en üstte; Diyez-bemol dersinde bemol sekmesi korunur (R10); "Ezber cümleleri" →
  "Kolay hatırla" (R33; `calisma.json` altın tablosunda bu başlıklar elle değişti); tur sonunda bir kez "Serini koru" teklifi (R8, `ReminderOffer`, yeni ayar `reminderOffered`); paylaşım mesajlarının
  sonunda App Store bağlantısı (R32, `AppStoreLink`, Apple ID 6837820383; ekleme `AppButton` ve haftalık rapor
  düğmelerinde, altın tablolardaki metinler bağlantısız kalır).
- **0.9 karşılaştırması (27 Kasım):** dört `inceleyici` ile envantere göre ekran ekran bakıldı; düzeltilenler: sekmeye
  geçince sayfa yeniden kurulur (sekmeler yeniden kurulmaz: `AppRoot` en üste kaydırır, Ana sayfa / Öğren / İlerleme durumlarını sıfırlar; web gibi en üstten ve güncel ayarla), ipucu turu katmanı bütün
  dokunuşları tutar, Ritmi Tut'ta çoklu dokunuş (`UI/TouchDownPad`) ve bitiş sesi kesilmez, akor şıkları 60 pt (iç boşluk
  dahil), süre sayacı başlangıca bağlı, tanıtım satır araları, yer tutucu rengi `textFaint`, açılış notalarının solması,
  Hareketi azalt'ta açılış anında kalkar, Sistem temasında pencere ayarı da güncellenir.
- **Kullanıcı testi revizeleri (yalnız native, 28 Kasım; `docs/ozellikler/kullanici-testi-revize.md`):** ad Solfado;
  tanıtım 6 adım (`OnboardingStep`: giriş+ad, Do, Sol, öğretmen, `setup` = Ayarların, hazır; denemede doğru tuştan 1 sn
  sonra kendiliğinden geçiş); Ana sayfada seri hapına dokununca balon (`HomeContent.streakTip`); günün meydan okuması
  oynandıysa "Yeni meydan okuma yarın"; telefon yan çevrilince şıklı sorularda solda soru, sağda şıklar (`QuizScreen`,
  `ChordQuizScreen`); akor turunda soru açılınca akor bir kez çalar; Ritmi Tut'ta alana dokunmak turu başlatır
  (`RhythmTapRound.tapStarts`); **toplam çalışma süresi** (`AppStats.studySeconds`, istatistik kaydında; eski kayıtta
  son turların süreleriyle başlar): `AppView.countsStudyTime` ekranlarında (turlar, oyunlar, düello, dersler) uygulama
  öndeyken `AppModel.updateStudyClock` sayar, tek parça en çok 30 dk; profil resmi hep mor (renk seçimi kalktı,
  `avatarColor` kayıtta durur ama kullanılmaz); Ayarlar › Yardım ve destek (`AppView.help`, `HelpContent`); düello ad
  kutuları boş (`DuelGame.playerNames`); paylaşımlar düz metin (`UI/ShareTextLink`, WhatsApp'ta yalnız bağlantı
  gitmesin).
- **Ayarlar düzeni (yalnız native, `docs/ozellikler/ayarlar.md`):** dört kart (Çalışma · Sorular · Ses ve bildirim ·
  Diğer); satırda o anki değer, dokununca seçim penceresi (`UI/SettingsRows.swift`, değer yazıları `SettingsText`).
  Çalışılacak notalar ayrı ekran (`AppView.notes`). Hatırlatma saati Ayarlar'da satır ("19:00 ›"), tanıtımda büyük kutu.
- **Hesap (`docs/ozellikler/veri-kullanici-hesabinda.md`, ekranlar ve kurallar `hesap.md`):** Misafir / Apple / Google.
  Hesap = kullanıcının kendi bulutu: Google'da Drive'ın gizli uygulama klasöründe `solfado-ilerleme.json`
  (`Logic/DriveStore.swift`, izin `drive.appdata`), Apple'da iCloud anahtar-değer deposu (`Logic/ICloudStore.swift`, anahtar
  `solvato_syncDoc`). Sunucumuza kimlik, ad ya da ilerleme gitmez. Okuma, birleştirme, yazma, çakışma ve başka cihazda
  silme kuralları `Logic/CloudSync.swift`; belge ve cihaz paylarıyla birleştirme `Logic/Sync.swift`; yaş ve metinler
  `App/Account.swift`; Google adresleri ve belirteçler `App/GoogleSession.swift`. Uygulama `Solvato/Account/` (servis, Keychain,
  Apple/Google girişi, ekranlar; ağ yalnız `AccountNetwork.swift`'te). Var olan hesaba girişte cihazdaki Misafir ilerlemesi
  silinir (`AppModel.discardGuestProgress`); saklanan eşitleme kaydı (`solvato_sync_v1`) olan cihazda silinmez, birleşir.
  **Geçiş:** eski sürümün sunucudaki hesabı ilk açılışta buluta yazılır, geri okunup doğrulanınca sunucudan silinir
  (`CloudSync.migrate`; yeni sürümden 60 gün sonra bu kod kaldırılır, `docs/ACIK-ISLER.md` 6). Kayıtlar `solvato_sync_v1`,
  `solvato_account_v1`; `AppModel.onChange` eşitlenen veri değişince haber verir. Uygulama karşılama ekranıyla açılır
  (`AccountWelcome`, `AccountChoice(mode: .welcome)`; Misafir seçilince `Settings.welcomeDone`, eşitlenmez); hesap Ayarlar ›
  Hesap'ta. Yeni hesapta Apple/Google'ın ilk adı "Adın" kutusuna öneri (`AccountName`, yalnız cihazda). Google logosu
  `Assets.xcassets/GoogleG`.
- **Kullanım verisi (`veri-kullanici-hesabinda.md` "Kullanım verisi"):** kimliksiz sayımlar kendi sunucumuza (`solvato-admin`
  `POST /v1/counts`; panel aynı repoda). Cihaz numarası, sıra numarası ve saat yok, yalnız gün. Sayım listesi ve alanları tek
  yerde: `SolvatoCore/App/Analytics.swift` (sunucudaki `analytics.ts` ile aynı; kayıt `AnalyticsState`, anahtar
  `solvato_analytics_v1`: açık/kapalı, kurulum günü ve "bir kez" gidenlerin işaretleri; hepsi telefonda kalır). Bir kez
  gidenler: `install`, `active_day` (gün), `active_week` ve `week_profile` (hafta), `return` (1/7/30. gün), `first`.
  Olayları `AppModel.track` üretir; tanıtım adımları ve hesap olayları ekranlardan/hesap servisinden. Uygulama
  `Solvato/Analytics/` (`AnalyticsService`: açılışta ve arka plana geçerken en çok 200'lük partiler; ağ yalnız
  `AnalyticsNetwork.swift`'te). Tanıtımda Gizlilik kartı, Ayarlar › Diğer'de "Kullanım verisi paylaş"; güncellemeyle gelen
  kullanıcıya bir kez bildirim, görünmeden hiçbir şey gitmez. UI test senaryolarında hiçbir şey kaydedilmez. Aylık özet
  `scripts/aylik-durum.py`.
- **Mesaj alanı (soru ve akor turu, `docs/ozellikler/kullanici-testi-revize-2.md` §2):** soru kartının boyu cevaptan
  ve ipucundan bağımsız; kartın hemen altında yüksekliği ayrılmış tek alan (`UI/QuizMessageArea`): cevaptan önce ipucu,
  doğruda "Doğru! Bu nota Sol", yanlışta "Senin cevabın: Fa · Doğru cevap: Sol" ve açıklama, süre dolunca "Süre doldu ·
  Doğru cevap: Sol". İçerik `SolvatoCore/App/QuizMessage.swift` (`QuizRound.message`, `ChordRound.message`; VoiceOver
  duyurusu da buradan). "İpucu" düğmesi (`HintButton`) kartın sağ üstünde; akor turunda içerik formül. Süre çubuğu ve
  "Sıradaki"nin yeri hep ayrılır: klavye ve şıklar kaymaz. Dikey ekranda soru ve akor turu kaydırılmaz
  (Ceren, 29 Kasım): kart kalan yere göre küçülür (`promptCard(fill:)`; kulak düğmesi dar kartta küçük, akor turunda
  klavyeler ekran yüksekliğine göre); yalnız xLarge'dan büyük yazıda kaydırılabilir düzen.
- **Öğren'de çalış (`kullanici-testi-revize-2.md` §1):** soru ya da akor turu %60'ın altında bitince sonuçta ikincil
  düğme; konu → ders tablosu `LessonTopic.lessonId`, kural `StudySuggestion` (`ResultContent.swift`); düğme
  `AppModel.studyFromResult` (Öğren sekmesinin üstünde ders).
- **Kelimelerle ritim ve Beşliler çemberi (Öğren dersleri, `docs/ozellikler/ogren-ritim-besliler.md`):** yalnız Öğren'de
  (soru, oyun ya da öğretmen kodu konusu değil). Kelimelerle ritim: yedi şehrin hecesi ve tek vuruşluk kalıbı
  `SolvatoCore/Logic/CityRhythm.swift`; dinleme ve "Birlikte vur" akışı `App/CityRhythmSession.swift` (60 BPM, bir ölçü
  tık + kalıp dört kez, puan Ritmi Tut kuralıyla; XP ve istatistik vermez); nota grubu porte çizgisiz
  (`NotationLayout.rhythmFigure`); ekran `Screens/Lessons/CityRhythmLesson.swift`. Beşliler çemberi: 12 dilim, donanımlar
  ve diziler `Logic/CircleOfFifths.swift` (adlar harf sırasıyla hesaplanır: Fa♯ majörde Mi♯); porte `Staves.keyScale`;
  ekran `Screens/Lessons/CircleOfFifthsLesson.swift` (iPad'de ve yatayda çember ile kart yan yana). Sayma ışıkları ortak:
  `UI/BeatCountLights` (Ritmi Tut da kullanır).
- **Seviye kartı:** Ana sayfada dokununca Ayarlar açılır ve seviye penceresi açık gelir
  (`AppModel.openLevelSettings`, `levelPickerRequested`; `ChoiceRow(autoOpen:)`). Profil'de seviye kartı yok.
- **Ana ekran ve kilit ekranı widget'ı (`docs/ozellikler/widget.md`, `kilit-ekrani-widget.md`):** "Solfado · Bugün",
  ana ekranda Küçük ve Orta, kilit ekranında yuvarlak, dikdörtgen ve tek satır (`AccessoryWidgetView`: iOS'un camı,
  saatin rengi, `Gauge`, kayan rakam, Solfie siluet; yazılar `WidgetContent.rectTitle/rectDetail/inlineText`); uzantı hedefi
  `SolvatoWidget` (`com.solvato.app.widget`, `project.yml`). Ne gösterileceği (halka, seri, 18:00 ve 22:00 uyarıları,
  hafta şeridi, Solfie'nin pozu, yenilenme saatleri) `SolvatoCore/App/WidgetSnapshot.swift`'te (testli). Uygulama özeti
  (yalnız sayılar) `Solvato/Widget/WidgetBridge.swift` ile istatistik ya da hedef değişince ve arka plana geçerken yazar;
  kayıt `Shared/WidgetStore.swift`: App Group yerine ortak anahtar zinciri grubu (`TAKIM.com.solvato.shared`,
  `SolvatoKeychainGroup`), varsayılan imza profilinde izinli, elle ayar yok. Uygulamanın kendi grubu entitlements'ta
  ilk sırada: hesap kayıtları orada kalır. Tema, yazı tipi, ikon ve Solfie uygulamadan paylaşılır. Dokununca
  `solfado://today` bugünün turunu başlatır (`AppModel.openFromWidget`, `WidgetLink`: Bugün kartıyla aynı
  `startQuiz(.all)`; açık tur kaybolmaz, tanıtım bitmemişse tur başlamaz, turdan çıkınca Ana sayfa); eski
  `solfado://home` Ana sayfayı açar. Tur sonucunda bir kez widget önerisi
  (`WidgetOffer`: seri ≥ 2 ve bugünkü hedef tamam, widget ekli değil; `Settings.widgetOffered`, eşitlenmez) ve "Nasıl
  eklenir?" penceresi.
- **Meydan okuma bağlantısı (`meydan-okuma-baglantisi.md`):** "Kodu gönder" ve günün meydan okumasında "Sonucu paylaş"
  metninin son satırı `https://solvato.solfado.workers.dev/m/KOD` ya da `/g` (`SolvatoCore/Logic/ChallengeLink.swift`,
  `AppStoreLink.appended(to:link:)`); bu mesajlarda mağaza satırı yok, paylaşım menüsündeki "Kopyala" yalnız kodu alır (`GameResultContent.shareCopy`). Uygulama yüklüyse evrensel bağlantıyla açılır (`Solvato.entitlements`
  `applinks:`; `AppRoot` `onOpenURL` → `AppModel.openChallengeLink`): geçerli kodda tur başlar, bozuk ya da bu telefonda oynanmış
  kodda (`AppModel.acceptChallenge`) Arkadaşına meydan oku ekranı kutu dolu ve uyarılı (`challengePrefill`), `/g` Günün meydan okuması; tanıtımda bekletilir, cevaplı
  turda önce çıkış onayı (`stayInRound`). Yüklü değilse sunucu telefonu doğrudan mağazaya yönlendirir, bilgisayarda
  indirme sayfası (`solvato-admin` `links.ts`). App ID'deki "Associated Domains" yeteneğini `testflight.yml` açar.
- **Bize yaz (`veri-kullanici-hesabinda.md`):** Ayarlar › Yardım ve destek › Bize yaz telefonun e-posta uygulamasını hazır
  alıcı, konu ve sürüm satırıyla açar (`Solvato/Support/MailOpener.swift`, metinler `SolvatoCore/App/Support.swift`). E-posta
  uygulaması yoksa adres ve "Kopyala" (`AppView.contact`, `Screens/ContactScreen.swift`). Uygulama mesaj göndermez.
- **Turdan çıkış (yalnız native, `docs/ozellikler/tur-ekranlari.md`):** ✕ ve kenardan kaydırma `AppModel.exitRound`'u
  çağırır: turda cevap verildiyse (`roundHasAnswers`, ekran `hasAnswers`'tan bildirir) onay açılır, yoksa sormadan geri
  dönülür. Akor düellosunda da ✕.

## Tasarım sistemi

Kural: **ham renk ya da sayı yazılmaz.** Değerler `SolvatoCore/Tokens.swift` ve `Colors.swift`'te (web `tokens.ts`'ten
birebir alındı, `TokensTests` doğrular); SwiftUI tarafı `Solvato/Design/` (`Theme.swift`, `Typography.swift`).

| Grup                 | Ne zaman                                                                                                                                    |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `ThemeColor.*`       | Metin, zemin, kenarlık ve vurgu metinleri; **temaya duyarlı** (koyu/açık). Açık tema bunlarla çalışır.                                      |
| `PaletteColor.*`     | Temadan bağımsız sabit renkler: dolgu, gradyan, gölge. `.opacity(0.12)` ile saydamlaştırılır.                                               |
| `CategoryColor.*`    | Konu renkleri (treble, bass, accidentals, rhythm, writing, terms, chords, ear); `.base` dolgu, `.text` yazı.                                |
| `Radius`             | `xs 4 · sm 8 · md 12 · mdPlus 16 · lg 20 · xl 24 · pill`                                                                                    |
| `Space`              | `sN` = N × 4: `s0_5 2 · s1 4 · s1_5 6 · s2 8 · s2_5 10 · s3 12 · s3_5 14 · s4 16 · s5 20 · s6 24 · s7 28 · s8 32 · s9 36 · s10 40 · s12 48` |
| `FontSize`, `.ui(…)` | `xs 12 · sm 14 · md 16 · lg 20 · xl 24 · xxl 32`; `Font.ui` / `.mono` / `.term`, büyümeyen yerde `…Fixed`                                   |

Yazı rengi için `ThemeColor.*Text` (ör. `greenText`): koyu temada açık, açık temada okunur koyu ton. Okunan yazıda
`textFaint` kullanmayın (kontrast; yalnız yer tutucu ve süs).

Ekranlarda `spacing:`, `.padding(…)` ve `RoundedRectangle(cornerRadius:)` yalnız `Space` / `Radius` alır;
`SpacingScaleTests` elle yazılmış sayıyı yakalar. Çizim ölçüsü olan istisnanın üst satırına "ölçekten değil" yazılır
(logo harf arası, ayar anahtarı, klavye etiketi). Ortak parçalar `Solvato/UI/`; her biri tasarım sistemi önizlemesinde
(`DesignSystemScreen`, UI testi `testDesignSystem`) görünür. Yeni parça eklenince oraya da eklenir.

## Önemli kavramlar

- **Nota yazımı dili (`SolvatoCore/Notation/Notation.swift`)**: `"ts:4/4 q q h ||"` gibi kısa bir dizgeyi Bravura
  sembolleriyle partisyona çevirir; çizim listesi `Notation/Drawing.swift`, ekranda `Notation/DrawingView.swift`.
- **Seviyeler**: her soru 1–3 seviyede (Başlangıç / Orta / İleri). 50 soruda %80 doğrulukla seviye atlanır
  (`Logic/Progress.swift`).
- **Öğretmen kodu**: anahtar, seviye, sol ve fa anahtarı notaları (ayrı listeler), günlük hedef, tuş adları ve konular
  7 karakterlik koda girer (`K7M-2QXA`); eski 6 karakterli kodlar da okunur, notaları iki anahtara yazılır
  (`Logic/Codes.swift`, biçimi dosyanın içinde; ekran `TeacherScreen.swift`; `ogretmen-kodu-2.md`). Sunucu yok; bozuk
  girdi testleri `InputFuzzTests`.
- **Çalışılacak notalar**: sol anahtarı listesi `notes`, fa anahtarı listesi `notesBass` (kayıtta `solvato_notesBass`;
  yoksa sol listesiyle aynı). Soru seçimi sorunun anahtarına göre listeyi alır (`Settings.notes(for:)`).
- **Haftalık rapor**: bu takvim haftasının özeti öğretmene düz metin (`Logic/WeeklyReport.swift`).
- **Zorlandığın notalar**: en az 3 kez sorulup %70'in altında bilinen nota konumları (`App/ProgressContent.swift`).
- **Tur yıldızları**: yalnızca doğruluk, %50/%70/%90 → 1/2/3 yıldız; konu başına en iyisi saklanır.
- **Kulak**: soru bankası yok, her tur üretilir (önce Do + soru notası; akor türü); sesler `Audio/Synth.swift`.
- **Ünvanlar**: seviyeden ayrı, XP ile kazanılan 15 basamak (`Logic/Rank.swift`). "Seviye" yalnız Başlangıç/Orta/İleri.
- **Kaydırarak geri**: alt ekranlarda Apple'ın kendi geri hareketi; turlarda ve tur sonucunda `AppRoot`'un kenardan
  kaydırması (önceki ekran altta görünür; turda cevap varsa çıkış onayı).
- **Puan ver**: 5 farklı günde tur oynamış öğrenciye 3 yıldızlı tur sonunda (kutlama yoksa) mağaza puanı sorulur; tekrar
  120 gün ve yeni sürümden sonra (`Logic/ReviewAsk.swift`, kayıt `solvato_reviewAsk`, `docs/ozellikler/puan-ver.md`).
- **Gizlilik ve Lisanslar**: metinler `Resources/hukuk.json` (uygulamanın Gizlilik/Lisanslar ekranları ve
  `scripts/site.mjs` aynı dosyayı okur). Politika değişirse burada değişir; yeni yazı tipi ya da kod `licenses`'a.
- **Oyunlar (`Logic/Games.swift`)**: sunucusuz; aynı tohum iki telefonda aynı soruları üretir, meydan okuma kodu 40 bit.
- **Erişilebilirlik**: Dinamik Yazı (xSmall–xxxLarge, turlarda xxLarge), VoiceOver metinleri
  `App/AccessibilityText.swift`, Hareketi azalt `UI/Motion.swift` (`docs/ozellikler/erisilebilirlik-ipad.md`).
- **Web'den dökülen veriler**: altın tablolar (`Tests/.../Fixtures/`), `soru-bankasi.json`, `smufl.json`, `senaryolar.json`
  React sürümünden döküldü; üreten betikler `web-arsiv` dalında. Bundan sonra elle düzenlenir, testlerle birlikte.

## Lisanslar

Bu depo herkese açık ama kod ve içerik **tüm hakları saklı** (`LICENSE`): izinsiz kopyalanamaz, kullanılamaz.
Müzik sembolleri: Bravura; yazı tipleri: Outfit, JetBrains Mono (hepsi SIL Open Font License). Metinler `hukuk.json`.
