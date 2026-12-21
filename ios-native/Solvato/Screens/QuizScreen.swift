// Soru turu: üstte çıkış, adım noktaları ve doğru sayısı; soru kartı (porte, ritim, terim, yazım, kulak); altta
// klavye ya da şıklar; yanlışta açıklama ve "Sıradaki". Web karşılığı src/screens/QuizSession.tsx. Akış ve bütün yazılar
// SolvatoCore QuizRound'dan (testli); burada yalnızca çizim. iPad'de 2 oktav, yan ekranda 3 oktav ve iki sütun.
// Kartın boyu cevaptan ve ipucundan bağımsız; ipucu, doğru/yanlış ve süre doldu kartın hemen altındaki sabit mesaj
// alanında (UI/QuizMessageArea); süre çubuğu ve "Sıradaki"nin yeri hep ayrılır, klavye ve şıklar kaymaz
// (kullanici-testi-revize-2.md §2).
// Yan ekranda şıklı sorular (ritim, terim, yazım, kulak): solda soru, sağda şıklar; iki sütun ayrı kayar, ekran taşmaz
// (kullanici-testi-revize.md madde 5). Klavyeli soruda klavye altta tam genişlikte.
// Doğruda "ting" + başarı titreşimi + şıkta yeşil nabız + notanın zıplaması; yanlışta "dum" + hata titreşimi + sallanma.
// Telefonda klavyeyle cevaplarken ilk 3 turda "yan çevir" ipucu (6 sn; yan çevrilince bir daha çıkmaz).
import SolvatoCore
import SwiftUI
import UIKit

struct QuizScreen: View {
    let model: AppModel
    let questions: [Question]
    var noHints = false
    var timerSeconds: Int?

    @State private var round: QuizRound
    @State private var showExit = false
    @State private var flare = false
    @State private var startedAt = Date()
    /// "Yan çevir" ipucu: klavyeyle cevaplarken ilk 3 turda (web: dokunmatik ekran + piano modu + sayaç < 3)
    @State private var rotateHint: Bool
    /// iPad yatay ve en az 900 pt genişlikte (web tabletLand: dokunmatik, ≥900 px, yatay)
    @State private var wide = false
    @Environment(\.horizontalSizeClass) private var hClass
    @Environment(\.verticalSizeClass) private var vClass
    /// VoiceOver: sıradaki soruda odak sorunun başına gelir
    @AccessibilityFocusState private var questionFocused: Bool

    init(model: AppModel, questions: [Question], noHints: Bool = false, timerSeconds: Int? = nil) {
        self.model = model
        self.questions = questions
        self.noHints = noHints
        self.timerSeconds = timerSeconds
        _round = State(
            initialValue: QuizRound(
                questions: questions, prefersPiano: model.settings.inputMode == .piano, keyLabels: model.settings.keyLabels,
                noHints: noHints))
        let hint = model.settings.inputMode == .piano && model.persistence.rotateHintCount() < 3
        _rotateHint = State(initialValue: hint)
    }

    /// İki sütun ve 3 oktav: telefon yan çevrilmiş ya da iPad yatay (web useTwoColumn)
    private var land: Bool { vClass == .compact || (tablet && wide) }
    private var tablet: Bool { hClass == .regular && vClass == .regular }
    private var octaves: Int { land ? 3 : tablet ? 2 : 1 }
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Dikey ekranda her şey kaydırmadan sığar (çok büyük yazıda kaydırılır)
    private var fitsScreen: Bool { typeSize <= .xLarge }
    /// Kartın o anki yüksekliği: kulak sorusunun düğmesi dar kartta küçülür
    @State private var cardHeight: Double = 400

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ThemeColor.bg.color.ignoresSafeArea()
                VStack(spacing: 0) {
                    topBar
                    if let s = timerSeconds {
                        // Cevaptan sonra yeri boş kalır (soru alanı kaymasın)
                        TimerBar(seconds: round.seconds(base: s), running: round.answerState == .pending) {
                            finish(round.timeout(timeMs: elapsed))
                        }
                        .id(round.index)
                    }
                    if land && !round.usesPiano {
                        // Yan düzen, şıklı soru: solda soru başlığı ve kartı, sağda şıklar ve "Sıradaki"
                        HStack(alignment: .top, spacing: Space.s3_5) {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 0) {
                                    header
                                    promptCard(height: screenHeight)
                                    messageArea.padding(.top, Space.s2)
                                }
                                .padding(.bottom, Space.s3)
                            }
                            .scrollBounceBehavior(.basedOnSize)
                            .frame(width: (geo.size.width - 32 - 14) * 0.5)
                            ScrollView { answerArea() }
                                .scrollBounceBehavior(.basedOnSize)
                        }
                        .padding(.leading, Space.s4)
                    } else if land {
                        // Yan düzen, klavyeli soru (Ceren, 2 Aralık: yanlış cevap kutusu sığmıyordu): solda soru, kalan
                        // yüksekliği dolduran mesaj alanı ve "Sıradaki"; sağda kart; klavye altta tam genişlikte. Klavyenin
                        // altında "Sıradaki" için yer ayrılmaz.
                        HStack(alignment: .top, spacing: Space.s3_5) {
                            VStack(alignment: .leading, spacing: Space.s2) {
                                headerView(compact: true)
                                QuizMessageArea(message: round.message, flexible: true)
                                nextSlot.padding(.bottom, Space.s1)
                            }
                            .frame(width: (geo.size.width - 32 - 14) * 0.45)
                            promptCard(height: screenHeight).frame(maxHeight: .infinity)
                        }
                        .padding(.horizontal, Space.s4)
                        // Web: klavye/şıklar ızgaranın altında, tam genişlikte
                        answerArea(withNext: false).padding(.top, Space.s1_5)
                    } else if fitsScreen {
                        // Kaydırmasız düzen (Ceren, 29 Kasım): kart kalan yere göre küçülür; mesaj alanı, klavye/şıklar
                        // ve "Sıradaki"nin yeri sabit, ekran kaymaz ve kaydırılmaz
                        VStack(spacing: 0) {
                            header.padding(.horizontal, Space.s4)
                            promptCard(height: screenHeight, fill: true).padding(.horizontal, Space.s4).padding(.bottom, Space.s2)
                            messageArea.padding(.horizontal, Space.s4)
                            Spacer(minLength: 0)
                            answerArea()
                        }
                    } else {
                        // Çok büyük yazıda kaydırılabilir düzen
                        ScrollViewReader { proxy in
                            ScrollView {
                                VStack(alignment: .leading, spacing: 0) {
                                    header.padding(.horizontal, Space.s4)
                                    // Web clamp(…, 44vh, …): vh tam ekran yüksekliği
                                    promptCard(height: screenHeight).padding(.horizontal, Space.s4).padding(.bottom, Space.s2)
                                    messageArea.id(Self.messageID).padding(.horizontal, Space.s4).padding(.bottom, Space.s2)
                                }
                            }
                            .scrollBounceBehavior(.basedOnSize)
                            // Küçük telefonda mesaj alanı klavyenin altında kalmasın (Ceren, 26 Kasım): ipucu ya da sonuç
                            // gelince soru alanı mesajı gösterecek kadar kayar; sığıyorsa kaydırma olmaz
                            .onChange(of: round.message) { _, m in
                                guard m != .none else { return }
                                Task { @MainActor in
                                    try? await Task.sleep(for: .milliseconds(120))
                                    withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo(Self.messageID, anchor: .bottom) }
                                }
                            }
                        }
                        answerArea()
                    }
                }
                if showExit {
                    ExitConfirm(onStay: { showExit = false; model.stayInRound() }, onExit: { model.back() })
                }
            }
            .onChange(of: geo.size, initial: true) { _, sz in wide = sz.width >= 900 && sz.width > sz.height }
        }
        .onChange(of: octaves, initial: true) { _, o in round.octaves = o }
        // İpucu gösterildiyse sayaç bir artar; 6 sn sonra kapanır; telefon yan çevrilince bir daha çıkmaz
        .onAppear { if rotateHint { model.persistence.bumpRotateHint() } }
        .task(id: rotateHint) {
            guard rotateHint else { return }
            try? await Task.sleep(for: .seconds(6))
            rotateHint = false
        }
        .onChange(of: land, initial: true) { _, l in
            guard l else { return }
            model.persistence.bumpRotateHint(done: true)
            rotateHint = false
        }
        // Kenardan kaydırma çıkış onayını açar; onay açıkken kaydırma "Devam et" gibi kapatır (web data-back)
        .onChange(of: model.exitRequest) { _, _ in showExit.toggle() }
        // Cevap verildiyse ✕ ve kenardan kaydırma onay açar; yoksa sormadan çıkılır (tur-ekranlari.md)
        .onChange(of: round.hasAnswers, initial: true) { _, a in model.roundHasAnswers = a }
        .onChange(of: round.answeredCount, initial: true) { _, n in model.roundAnswered = n }
    }

    private var elapsed: Int { Int(Date().timeIntervalSince(startedAt) * 1000) }

    private func finish(_ outcome: QuizRound.Outcome) {
        // VoiceOver: "Doğru" / "Yanlış. Doğru cevap: Sol" / "Süre doldu. Doğru cevap: Sol"
        if outcome != .ignored, let a = round.answerAnnouncement { Announce.post(a, high: true) }
        switch outcome {
        case let .correct(f):
            Sound.play(Sounds.correctChime)
            Haptics.success()
            if f { flare = true }
            // Doğru cevapta 0,7 sn sonra sıradaki soru (alev de o kadar görünür)
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(700))
                flare = false
                next()
            }
        case .wrong:
            Sound.play(Sounds.wrongBuzz)
            Haptics.error()
        case .ignored: break
        }
    }

    private func next() {
        if let results = round.advance() {
            model.completeQuiz(results)
        } else {
            startedAt = Date()
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(150))
                questionFocused = true
            }
        }
    }

    // MARK: Üst çubuk
    private var topBar: some View {
        ZStack {
            HStack(spacing: Space.s1_5) {
                RoundDotsView(dots: round.dots, index: round.index)
                Text(verbatim: "\(round.index + 1)/\(round.questions.count)")
                    .font(.mono(FontSize.sm, .bold))
                    .foregroundStyle(ThemeColor.textMuted.color)
                    .padding(.leading, Space.s0_5)
                    .accessibilityHidden(true)
            }
            .animation(.easeInOut(duration: 0.3), value: round.index)
            HStack {
                RoundCloseButton { model.exitRound() }
                Spacer()
                Text(verbatim: "✓ \(round.score)")
                    .font(.mono(FontSize.sm, .bold))
                    .foregroundStyle(ThemeColor.greenText.color)
                    .padding(.vertical, Space.s1)
                    .padding(.horizontal, Space.s2_5)
                    .background(Capsule().fill(PaletteColor.green500.opacity(0.1)))
                    .overlay(Capsule().strokeBorder(PaletteColor.green500.opacity(0.25), lineWidth: 1))
                    .accessibilityLabel("\(round.score) doğru")
                    .overlay(alignment: .top) {
                        if flare {
                            StreakFlare { Icon(.flame, size: 20, fill: true).foregroundStyle(ThemeColor.orangeText.color) }
                                .offset(y: -24)
                                .allowsHitTesting(false)
                        }
                    }
            }
        }
        .padding(.top, Space.s3_5)
        .padding(.horizontal, Space.s4)
        .padding(.bottom, Space.s2_5)
    }

    // MARK: Soru başlığı
    private var header: some View { headerView(compact: false) }

    /// `compact`: yan düzende klavyeli soruda konu etiketi yok, soru bir boy küçük (mesaj alanına yer kalsın)
    private func headerView(compact: Bool) -> some View {
        let cc = round.categoryColor
        let size = compact ? FontSize.md : FontSize.lg
        return VStack(alignment: .leading, spacing: 0) {
            if !compact {
                Text(round.categoryLabel)
                    .font(.ui(FontSize.xs, .bold))
                    .tracking(em: 0.1, size: FontSize.xs)
                    .foregroundStyle(cc.text.color)
                    .padding(.vertical, Space.s1)
                    .padding(.horizontal, Space.s2_5)
                    .background(Capsule().fill(cc.base.opacity(0.14)))
                    .overlay(Capsule().strokeBorder(cc.base.opacity(0.2), lineWidth: 1))
                    .padding(.bottom, Space.s2)
            }
            Text(round.question.questionText)
                .font(.ui(size, .bold))
                .tracking(em: -0.02, size: size)
                .foregroundStyle(ThemeColor.text.color)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, compact ? 0 : Space.s3)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($questionFocused)
        }
        // Sola dayalı (web ve Android gibi); kaydırmasız düzende üstteki VStack ortalamasın (Ceren, 9 Aralık)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Soru kartı
    /// `fill`: kaydırmasız düzende kart kalan yeri doldurur (en çok eski boyu kadar), içerik sığacak kadar küçülür
    private func promptCard(height: Double, fill: Bool = false) -> some View {
        let q = round.question
        // Boy cevaptan ve ipucundan bağımsız (revize-2 §2): yalnız soru türüne ve ekrana göre
        let minH: Double =
            q.category == .writing
            ? 0
            : round.isNote
                ? (land ? 0 : min(400, max(240, height * 0.44)))
                : land ? 140 : min(340, max(200, height * 0.38))
        let flexible = fill && q.category != .writing
        return VStack(spacing: 0) {
            Spacer(minLength: 0)
            promptContent
            Spacer(minLength: 0)
        }
        .padding(q.category == .writing ? EdgeInsets(top: Space.s3, leading: Space.s3_5, bottom: Space.s3, trailing: Space.s3_5) : EdgeInsets())
        .frame(maxWidth: .infinity, minHeight: flexible ? 0 : minH, maxHeight: flexible ? minH : nil)
        .onGeometryChange(for: Double.self) { $0.size.height } action: { cardHeight = $0 }
        .background(RoundedRectangle(cornerRadius: Radius.lg).fill(ThemeColor.paper.color))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(ThemeColor.border.color, lineWidth: 1))
        .overlay(alignment: .topTrailing) {
            if round.hintAvailable {
                HintButton(on: round.showHint) { round.showHint.toggle() }.padding(.top, Space.s2_5).padding(.trailing, Space.s3)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        .popInOnAppear()
        .id(round.index)
    }

    @ViewBuilder
    private var promptContent: some View {
        let q = round.question
        switch q.category {
        case .ear:
            if let ear = q.ear {
                EarPromptView(
                    prompt: ear, answerState: round.answerState, soundOn: model.settings.soundKeys, compact: cardHeight < 190
                ) { model.settings.soundKeys = true }
            }
        case .writing:
            Text("Dört yazımdan sadece biri doğru. Doğru olanı seç.")
                .font(.ui(FontSize.sm))
                .foregroundStyle(ThemeColor.textMuted.color)
                .multilineTextAlignment(.center)
        case .noteIdentification:
            if let y = q.noteY, let clef = q.clef {
                MusicalStaffView(
                    clef: clef, noteY: y, ledgerLines: q.ledgerLines ?? [], accidental: q.accidental,
                    feedback: round.answerState == .correct ? .correct : round.answerState == .wrong ? .wrong : nil,
                    maxHeight: land ? 130 : nil,
                    // "Porte: Sol anahtarı, bir nota": notanın adı ve yeri okunmaz
                    label: round.promptAccessibilityLabel ?? "")
            }
        case .rhythm:
            if let score = q.score ?? NotationLayout.rhythmScore(rhythmType: q.rhythmType ?? "", displayText: q.displayText) {
                NotationView(score: score, maxW: q.score == nil ? 220 : nil).padding(.horizontal, Space.s3)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(AccessibilityText.rhythmStaff)
                    .accessibilityAddTraits(.isImage)
            } else {
                Text(q.displayText ?? "")
                    .font(.ui(FontSize.xl, .bold))
                    .foregroundStyle(ThemeColor.notation.color)
                    .minimumScaleFactor(0.6)
                    .padding(.vertical, Space.s3)
            }
        case .musicalTerms:
            if let score = round.termScore {
                // Terimin kendisi okunur (cevap değil)
                NotationView(score: score).padding(.horizontal, Space.s3)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(round.promptAccessibilityLabel ?? "")
                    .accessibilityAddTraits(.isImage)
            } else {
                let t = round.termText
                Text(t)
                    .font(.termFixed(t.count <= 4 ? 72 : 38.4, .regular))
                    .foregroundStyle(ThemeColor.termSymbol.color)
                    .multilineTextAlignment(.center)
                    .shadow(color: PaletteColor.violet500.opacity(0.4), radius: 12)
                    .minimumScaleFactor(0.5)
                    .padding(.vertical, Space.s3)
            }
        }
    }

    // MARK: Mesaj alanı
    private static let messageID = "message"

    /// Kartın altındaki sabit alan: ipucu, doğru, yanlış, süre doldu
    private var messageArea: some View {
        QuizMessageArea(message: round.message)
            // "Yan çevir" ipucu cevaptan önce boş duran mesaj alanında (Ceren, 2 Aralık: klavyenin üstüne geliyordu)
            .overlay(alignment: .top) {
                if !land && !tablet && rotateHint && round.usesPiano && round.message == .none {
                    RotateHintView(inset: false) { rotateHint = false }
                }
            }
    }

    // MARK: Cevap alanı
    /// `withNext`: "Sıradaki"nin yeri klavyenin/şıkların altında (yan düzende klavyeli soruda sol sütunda)
    private func answerArea(withNext: Bool = true) -> some View {
        VStack(spacing: 0) {
            if round.usesPiano {
                QuizPianoView(
                    keys: round.pianoKeys,
                    height: Piano.quizHeight(screenHeight: screenHeight, tall: land),
                    disabled: round.answerState != .pending,
                    isCorrect: model.revealAnswers ? { [round] in round.isCorrectAnswer($0) } : nil
                ) { key in
                    finish(round.answer(key.answer, timeMs: elapsed))
                }
                .padding(.horizontal, Space.s2_5)
                .padding(.bottom, Space.s3)
            } else {
                choices
            }
            if withNext { nextSlot.nextPadding() }
        }
        .background(ThemeColor.bg.color)
    }

    /// "Sıradaki"nin yeri hep ayrılır: yanlış cevapta klavye/şıklar yukarı kaymaz (revize-2 §2). Gizliyken düğme değil,
    /// aynı boyda görünmez yer tutucu (VoiceOver ve UI testleri düğmeyi görmesin)
    @ViewBuilder
    private var nextSlot: some View {
        if round.answerState == .wrong {
            Button { next() } label: { nextLabel }.buttonStyle(.plain)
        } else {
            nextLabel.hidden().accessibilityHidden(true)
        }
    }

    /// "Sıradaki" / "Turu bitir" düğmesinin görünümü
    private var nextLabel: some View {
        Text(round.nextTitle)
            .font(.ui(FontSize.md, .bold))
            .tracking(em: -0.01, size: FontSize.md)
            .foregroundStyle(Brand.onPrimary.color)
            .frame(maxWidth: .infinity)
            .padding(Space.s3_5)
            .background(CSSLinearGradient(.primaryFlat).clipShape(RoundedRectangle(cornerRadius: Radius.lg)))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(PaletteColor.violet500.opacity(0.3), lineWidth: 1))
            .shadow(color: PaletteColor.violet600.opacity(0.45), radius: 10, y: 4)
    }

    /// Web'deki vh: pencerenin tam yüksekliği. Telefonda ekranla aynı; iPad'de Split View / Stage Manager penceresi
    private var screenHeight: Double {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return Double(scene?.keyWindow?.bounds.height ?? scene?.screen.bounds.height ?? 844)
    }

    private var choices: some View {
        let q = round.question
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s2_5), GridItem(.flexible(), spacing: Space.s2_5)], spacing: Space.s2_5) {
            ForEach(q.options, id: \.self) { opt in
                let state = round.optionState(opt)
                let (bg, border, fg, glow): (Color, Color, Color, Color) =
                    switch state {
                    case .correct, .reveal:
                        (PaletteColor.green500.opacity(0.15), PaletteColor.green500.color, ThemeColor.greenText.color, PaletteColor.green500.opacity(0.35))
                    case .wrong: (PaletteColor.red500.opacity(0.13), PaletteColor.red500.color, ThemeColor.redText.color, PaletteColor.red500.opacity(0.3))
                    case .idle: (ThemeColor.fill.color, ThemeColor.border.color, ThemeColor.textSecondary.color, .clear)
                    }
                Button { finish(round.answer(opt, timeMs: elapsed)) } label: {
                    Group {
                        if let score = q.optionScores?[opt] {
                            NotationView(score: score, maxW: 170)
                                .overlay(alignment: .topLeading) {
                                    Text(opt).font(.ui(FontSize.xs, .bold)).opacity(0.7).offset(x: 4, y: 0)
                                }
                                .padding(.vertical, Space.s2)
                                .padding(.horizontal, Space.s1_5)
                                .frame(maxWidth: .infinity, minHeight: 100)
                        } else {
                            Text(opt)
                                .font(.ui(FontSize.md, .semibold))
                                .multilineTextAlignment(.center)
                                .padding(.vertical, Space.s4)
                                .padding(.horizontal, Space.s3_5)
                                .frame(maxWidth: .infinity, minHeight: 64)
                        }
                    }
                    .foregroundStyle(fg)
                    .background(RoundedRectangle(cornerRadius: Radius.lg).fill(bg))
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(border, lineWidth: 1))
                    .overlay(alignment: .trailing) {
                        if state == .reveal {
                            Text("✓").font(.ui(FontSize.sm)).foregroundStyle(ThemeColor.greenText.color).padding(.trailing, Space.s3)
                        }
                    }
                    .shadow(color: glow, radius: 7)
                    .correctPulse(state == .correct, cornerRadius: Radius.lg)
                    .shake(state == .wrong)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(round.answerState == .pending)
                // Yalnız UI test senaryosunda (mağaza görselleri): doğru şık test kimliği alır, görünmez
                .accessibilityIdentifier(model.revealAnswers && round.isCorrectAnswer(opt) ? "dogru-cevap" : "")
            }
        }
        .padding(.horizontal, Space.s4)
        .padding(.bottom, Space.s4)
        .id(round.index)
    }
}

/// Zaman yarışı çubuğu: kalan saniye ve daralan çizgi; süre dolunca onTimeout (web TimerBar)
private struct TimerBar: View {
    let seconds: Int
    /// Cevap verilince çubuk gizlenir ama yeri kalır
    var running = true
    let onTimeout: () -> Void
    @State private var started = Date()

    var body: some View {
        // Tıklar başlangıç anına bağlı: ekran yeniden çizilse de (ör. İpucu) sayaç tam saniyelerde ilerler (web setInterval 1 sn)
        TimelineView(.periodic(from: started, by: 1)) { ctx in
            let left = max(0, seconds - Int((ctx.date.timeIntervalSince(started) + 0.001).rounded(.down)))
            let pct = Double(left) / Double(max(seconds, 1)) * 100
            let color = (pct > 50 ? PaletteColor.green500 : pct > 25 ? PaletteColor.amber500 : PaletteColor.red500).color
            HStack(spacing: Space.s2_5) {
                Text(verbatim: "\(left)").font(.mono(FontSize.sm, .bold)).foregroundStyle(color).frame(minWidth: 16)
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(ThemeColor.fillStrong.color)
                        Capsule().fill(color).frame(width: g.size.width * Double(left) / Double(max(seconds, 1)))
                            .animation(.linear(duration: 1), value: left)
                    }
                }
                .frame(height: 3)
            }
            .padding(.horizontal, Space.s4)
            .padding(.bottom, Space.s2)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(AccessibilityText.timeLeft(left))
            .opacity(running ? 1 : 0)
            .accessibilityHidden(!running)
            .onChange(of: left) { _, l in
                guard running else { return }
                // VoiceOver: her saniye değil, yalnız son 3 saniye
                if AccessibilityText.announcesTime(l) { Announce.post("\(l)") }
                if l == 0 { onTimeout() }
            }
        }
        .onAppear { started = Date() }
    }
}

/// Kulak sorusunun üst alanı (web EarPrompt): açılınca 0,35 sn sonra bir kez çalar; dokununca tekrar. Nota → referans Do,
/// ara, soru notası; akor → notalar tek tek, sonra birlikte. Çalarken halka yayılır. Ses kapalıysa "Sesi aç".
struct EarPromptView: View {
    let prompt: EarPrompt
    let answerState: AnswerState
    let soundOn: Bool
    /// Dar kartta küçük düğme, yazısız (kaydırmasız düzen)
    var compact = false
    let onEnableSound: () -> Void
    @State private var playing = 0

    var body: some View {
        let base = CategoryColor.ear.base
        let size: Double = answerState == .pending && !compact ? 104 : 64
        if !soundOn {
            VStack(spacing: 0) {
                Text("Ses kapalı").font(.ui(FontSize.md, .bold)).foregroundStyle(ThemeColor.text.color)
                Text("Kulak soruları için sesi açman gerek.")
                    .font(.ui(FontSize.sm))
                    .foregroundStyle(ThemeColor.textMuted.color)
                    .padding(.top, Space.s1)
                    .padding(.bottom, Space.s3_5)
                Button(action: onEnableSound) {
                    Text("Sesi aç")
                        .font(.ui(FontSize.md, .bold))
                        .foregroundStyle(PaletteColor.white.color)
                        .padding(.horizontal, Space.s5)
                        .frame(minHeight: 44)
                        .background(Capsule().fill(PaletteColor.violet600.color))
                }
                .buttonStyle(.plain)
            }
            .multilineTextAlignment(.center)
            .padding(Space.s5)
        } else {
            VStack(spacing: answerState == .pending ? 14 : 8) {
                Button(action: play) {
                    Icon(.speaker, size: (size * 0.42).rounded())
                        .foregroundStyle(CategoryColor.ear.text.color)
                        .frame(width: size, height: size)
                        .background(Circle().fill(base.opacity(playing > 0 ? 0.22 : 0.12)))
                        .overlay(Circle().strokeBorder(base.opacity(0.5), lineWidth: 2))
                        .overlay { if playing > 0 { EarPulse(color: base.color).padding(-8) } }
                }
                .buttonStyle(.plain)
                // "Dinle, düğme": notanın adı okunmaz
                .accessibilityLabel(AccessibilityText.listen)
                Text(
                    answerState != .pending
                        ? "Bir daha dinlemek için dokun"
                        : { if case .note = prompt { return "Tekrar dinlemek için dokun" } else { return "Notalar tek tek, sonra birlikte çalınır · tekrar dinlemek için dokun" } }()
                )
                .font(.ui(FontSize.sm))
                .foregroundStyle(ThemeColor.textMuted.color)
                .multilineTextAlignment(.center)
                .lineLimit(compact ? 1 : nil)
                .minimumScaleFactor(0.8)
            }
            .padding(.vertical, answerState == .pending && !compact ? 16 : 8)
            .padding(.horizontal, Space.s4)
            .animation(.easeInOut(duration: 0.2), value: answerState)
            .animation(.easeInOut(duration: 0.2), value: playing > 0)
            // Soru açılınca kendiliğinden bir kez
            .task(id: prompt) {
                try? await Task.sleep(for: .milliseconds(350))
                if !Task.isCancelled { play() }
            }
        }
    }

    private func play() {
        let ear = Sounds.ear(prompt)
        Sound.play(ear.voices)
        playing += 1
        let token = playing
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(ear.duration))
            if playing == token { playing = 0 }
        }
    }
}

/// Çalarken düğmenin çevresinde yayılan halka (web earPulse: 1 sn, 0,92 → 1,25, saydamlaşarak, sürekli)
private struct EarPulse: View {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduce

    var body: some View {
        if reduce {
            Circle().strokeBorder(color.opacity(0.45), lineWidth: 2)
        } else {
            TimelineView(.animation) { tl in
                let t = tl.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1)
                let e = UnitCurve.easeOut.value(at: t)
                Circle().strokeBorder(color.opacity(0.45), lineWidth: 2)
                    .scaleEffect(0.92 + (1.25 - 0.92) * e)
                    .opacity(0.9 * (1 - e))
            }
        }
    }
}

private extension View {
    /// "Sıradaki" düğmesinin ve yer tutucusunun boşlukları
    func nextPadding() -> some View { padding(.top, 8).padding(.horizontal, Space.s4).padding(.bottom, Space.s3) }
}
