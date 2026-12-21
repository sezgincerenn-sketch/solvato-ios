// Akor turu: üstte çıkış, adım noktaları ve XP; soru kartı (tür etiketi, seviye, sağ üstte "İpucu", soru, isteğe bağlı
// 15 sn halkası, "Dinle", porte / basılı klavye / akor adı); kartın altında sabit mesaj alanı (ipucu: akorun formülü;
// doğru, yanlış, süre doldu; UI/QuizMessageArea, kullanici-testi-revize-2.md §2); şıklar ya da akor klavyesi ve
// "Seçilen" satırı; altta ana düğme. Web src/screens/ChordQuizSession.tsx. Akış ve yazılar SolvatoCore
// ChordRound'dan (testli). "Dinle" akoru arpej çalar; doğruda başarı, yanlışta ve süre dolunca hata titreşimi; şıklarda
// nabız / sallanma. Akoru basarken telefonda ilk turlarda "yan çevir" ipucu (yan çevrilince bir daha çıkmaz).
// Her soru açılınca akor bir kez çalınır (Ses kapalıysa çalmaz). Telefon yan çevrilince solda soru kartı, sağda şıklar ya
// da klavye ve ana düğme (kullanici-testi-revize.md madde 5, 6).
import SolvatoCore
import SwiftUI

struct ChordQuizScreen: View {
    let model: AppModel
    @State private var round: ChordRound
    @State private var showExit = false
    @State private var shownAt = Date()
    @State private var playingChord = false
    /// "Yan çevir" ipucu (web: dokunmatik ekran + sayaç < 3; akor turunda sayaç artmaz, süre yok)
    @State private var rotateHint: Bool
    @Environment(\.horizontalSizeClass) private var hClass
    @Environment(\.verticalSizeClass) private var vClass
    /// VoiceOver: sıradaki soruda odak sorunun başına gelir
    @AccessibilityFocusState private var questionFocused: Bool
    private let timerOn: Bool

    init(model: AppModel) {
        self.model = model
        timerOn = model.settings.timer
        _round = State(initialValue: ChordRound(level: model.settings.effectiveChordLevel))
        _rotateHint = State(initialValue: model.persistence.rotateHintCount() < 3)
    }

    private var land: Bool { vClass == .compact }
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Dikey ekranda her şey kaydırmadan sığar (çok büyük yazıda kaydırılır; Ceren, 29 Kasım)
    private var fitsScreen: Bool { typeSize <= .xLarge }
    /// Pencerenin yüksekliği: klavyeler küçük ekranda kısalır
    @State private var screenH: Double = 844
    /// Karttaki basılı klavye ("Tuşlardan bul") ve "Akoru bas" klavyesi
    private var cardPianoHeight: Double { land ? Piano.multiHeight : min(Piano.multiHeight, (screenH * 0.16).rounded()) }
    private var buildPianoHeight: Double { land ? Piano.multiHeight : min(Piano.multiHeight, (screenH * 0.19).rounded()) }
    private var tablet: Bool { hClass == .regular && vClass == .regular }

    private var elapsed: Int { Int(Date().timeIntervalSince(shownAt) * 1000) }

    var body: some View {
        ZStack {
            ThemeColor.bg.color.ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                if land {
                    // Yan düzen: solda soru, sağda cevaplar ve ana düğme; iki sütun ayrı kayar
                    HStack(alignment: .top, spacing: Space.s3_5) {
                        ScrollView {
                            VStack(spacing: 0) {
                                questionCard.padding(.bottom, Space.s2)
                                messageArea.padding(.bottom, Space.s2)
                            }
                        }
                        .scrollIndicators(.hidden)
                        .scrollBounceBehavior(.basedOnSize)
                        VStack(spacing: 0) {
                            ScrollView {
                                answers.padding(.bottom, Space.s2)
                            }
                            .scrollIndicators(.hidden)
                            .scrollBounceBehavior(.basedOnSize)
                            bottomBar
                        }
                    }
                    .padding(.horizontal, Space.s4)
                } else if fitsScreen {
                    // Kaydırmasız düzen: kartın çizimi kalan yere göre küçülür, mesaj alanı ve cevaplar sabit
                    VStack(spacing: 0) {
                        questionCard.padding(.bottom, Space.s2)
                        messageArea.padding(.bottom, Space.s2)
                        answers
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Space.s4)
                    bottomBar
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            questionCard.padding(.bottom, Space.s2)
                            messageArea.padding(.bottom, Space.s2)
                            answers
                        }
                        .padding(.horizontal, Space.s4)
                        .padding(.bottom, Space.s2)
                    }
                    .scrollIndicators(.hidden)
                    bottomBar
                }
            }
            if showExit { ExitConfirm(onStay: { showExit = false; model.stayInRound() }, onExit: { model.back() }) }
        }
        .onGeometryChange(for: Double.self) { $0.size.height } action: { screenH = $0 }
        .onChange(of: model.exitRequest) { _, _ in showExit.toggle() }
        // Cevap verildiyse ✕ ve kenardan kaydırma onay açar; yoksa sormadan çıkılır (tur-ekranlari.md)
        .onChange(of: round.hasAnswers, initial: true) { _, a in model.roundHasAnswers = a }
        .onChange(of: round.answeredCount, initial: true) { _, n in model.roundAnswered = n }
        .onChange(of: land, initial: true) { _, l in
            guard l else { return }
            model.persistence.bumpRotateHint(done: true)
            rotateHint = false
        }
        // Soru açılınca akor bir kez çalınır (kulak sorusundaki gibi 0,35 sn sonra; Ses kapalıysa Sound çalmaz)
        .task(id: round.index) {
            do {
                try await Task.sleep(for: .milliseconds(350))
                listenChord()
            } catch {}
        }
    }

    /// Şıklar ya da akor klavyesi
    @ViewBuilder
    private var answers: some View {
        if round.usesPiano { pianoArea } else { options.padding(.bottom, Space.s3_5) }
    }

    /// Akoru arpej çalar: notalar 0,22 sn arayla (web listenChord(true)); çalarken düğme koyulaşır
    private func listenChord() {
        guard !playingChord else { return }
        playingChord = true
        let notes = round.question.chord.notes
        Sound.play(Sounds.notes(notes.map { Pitch(name: Chords.pcKey[$0.pc], octave: $0.octave) }, gap: 0.22))
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(notes.count * 220 + 300))
            playingChord = false
        }
    }

    // MARK: Üst çubuk
    private var topBar: some View {
        HStack(spacing: Space.s2_5) {
            RoundCloseButton { model.exitRound() }
            HStack(spacing: Space.s0_5) {
                RoundDotsView(dots: round.dots, index: round.index, currentWidth: 14, width: 5, spacing: Space.s0_5, upcoming: .fillStrong)
                Text(verbatim: "\(round.index + 1)/\(round.questions.count)")
                    .font(.mono(FontSize.sm, .bold))
                    .foregroundStyle(ThemeColor.textMuted.color)
                    .padding(.leading, Space.s1)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity)
            .animation(.easeInOut(duration: 0.3), value: round.index)
            Text(verbatim: "\(round.score) XP")
                .font(.mono(FontSize.sm, .bold))
                .foregroundStyle(ThemeColor.violetText.color)
                .padding(.vertical, Space.s1)
                .padding(.horizontal, Space.s2_5)
                .background(Capsule().fill(PaletteColor.violet500.opacity(0.12)))
                .overlay(Capsule().strokeBorder(PaletteColor.violet500.opacity(0.25), lineWidth: 1))
        }
        .padding(.top, Space.s3_5)
        .padding(.horizontal, Space.s4)
        .padding(.bottom, Space.s2_5)
    }

    // MARK: Soru kartı
    private var questionCard: some View {
        let q = round.question
        let c = q.chord
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Space.s2) {
                Text(round.typeTag)
                    .font(.ui(FontSize.xs, .bold))
                    .tracking(em: 0.1, size: FontSize.xs)
                    .foregroundStyle(ThemeColor.violetText.color)
                    .padding(.vertical, Space.s0_5)
                    .padding(.horizontal, Space.s2_5)
                    .background(Capsule().fill(PaletteColor.violet500.opacity(0.14)))
                    .overlay(Capsule().strokeBorder(PaletteColor.violet500.opacity(0.3), lineWidth: 1))
                Text(round.levelLabel).font(.ui(FontSize.xs, .semibold)).foregroundStyle(ThemeColor.textMuted.color)
                Spacer()
                // Cevaptan sonra gizlenir ama yeri kalır (kart boyu değişmesin)
                HintButton(on: round.showFormula) { round.showFormula.toggle() }
                    .opacity(round.hintAvailable ? 1 : 0)
                    .allowsHitTesting(round.hintAvailable)
                    .accessibilityHidden(!round.hintAvailable)
            }
            .padding(.bottom, Space.s2_5)
            HStack(alignment: .top, spacing: Space.s2) {
                Text(round.prompt)
                    .font(.ui(FontSize.md, .bold))
                    .foregroundStyle(ThemeColor.textSecondary.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($questionFocused)
                if timerOn {
                    CountdownRing(seconds: ChordRound.timerSeconds, running: round.pending) {
                        guard round.pending else { return }
                        round.timeout(timeMs: elapsed)
                        Haptics.error()
                        if let a = round.answerAnnouncement { Announce.post(a, high: true) }
                    }
                    .id(round.index)
                }
                Button(action: listenChord) {
                    HStack(spacing: Space.s1_5) {
                        Icon(.speaker, size: 16)
                        Text("Dinle").font(.ui(FontSize.sm, .bold))
                    }
                    .foregroundStyle(ThemeColor.violetText.color)
                    .padding(.vertical, Space.s1_5)
                    .padding(.horizontal, Space.s3)
                    .background(RoundedRectangle(cornerRadius: Radius.md).fill(PaletteColor.violet500.opacity(playingChord ? 0.25 : 0.12)))
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.md).strokeBorder(PaletteColor.violet500.opacity(playingChord ? 0.55 : 0.25), lineWidth: 1))
                    .animation(.easeInOut(duration: 0.15), value: playingChord)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(AccessibilityText.listen)
            }
            .padding(.bottom, Space.s2_5)
            switch q.type {
            case .staff:
                ChordStaffView(chord: c, color: .palette(round.state == .correct ? .green500 : .violet500))
                    .padding(.top, Space.s1_5)
                    .padding(.horizontal, Space.s2)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.bg.color))
                    .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(ThemeColor.border.color, lineWidth: 1))
            case .keys:
                MultiPianoView(keys: round.pianoKeys, disabled: true, height: cardPianoHeight) { _ in }
                    .padding(.top, Space.s1)
                    .padding(.horizontal, Space.s0_5)
                    .padding(.bottom, Space.s2_5)
            case .build:
                VStack(spacing: Space.s0_5) {
                    Text(c.name).font(.ui(FontSize.xxl, .heavy)).tracking(em: -0.02, size: FontSize.xxl).foregroundStyle(ThemeColor.text.color)
                    Text(c.symbol).font(.mono(FontSize.lg, .bold)).foregroundStyle(ThemeColor.violetText.color)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Space.s2_5)
                .padding(.horizontal, Space.s3)
                .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.bg.color))
                .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(ThemeColor.border.color, lineWidth: 1))
            }
        }
        .padding(.top, Space.s3_5)
        .padding(.horizontal, Space.s4)
        .padding(.bottom, Space.s3)
        .background(RoundedRectangle(cornerRadius: Radius.lg).fill(ThemeColor.surface.color))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(ThemeColor.border.color, lineWidth: 1))
    }

    /// Kartın altındaki sabit alan: ipucu (formül), doğru, yanlış, süre doldu
    private var messageArea: some View {
        QuizMessageArea(message: round.message)
            // "Yan çevir" ipucu cevaptan önce boş duran mesaj alanında (akışın dışında, hiçbir şey kaymaz)
            .overlay(alignment: .top) {
                if !land && !tablet && rotateHint && round.usesPiano && round.message == .none {
                    RotateHintView(inset: false) { rotateHint = false }
                }
            }
    }

    // MARK: Şıklar
    private var options: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s2), GridItem(.flexible(), spacing: Space.s2)], spacing: Space.s2) {
            ForEach(round.question.options, id: \.id) { opt in
                let st = round.optionState(opt.id)
                let (bg, border, fg, glow): (Color, Color, Color, Color) =
                    switch st {
                    case .chosen:
                        (PaletteColor.violet500.opacity(0.14), PaletteColor.violet500.opacity(0.4), ThemeColor.violetTextSoft.color, PaletteColor.violet500.opacity(0.25))
                    case .correct, .reveal:
                        (PaletteColor.green500.opacity(0.14), PaletteColor.green500.color, ThemeColor.greenText.color, PaletteColor.green500.opacity(0.3))
                    case .wrong: (PaletteColor.red500.opacity(0.12), PaletteColor.red500.color, ThemeColor.redText.color, PaletteColor.red500.opacity(0.3))
                    case .idle: (ThemeColor.fill.color, ThemeColor.border.color, ThemeColor.textSecondary.color, .clear)
                    }
                Button { round.choose(opt.id) } label: {
                    VStack(spacing: Space.s0_5) {
                        Text(opt.name).font(.ui(FontSize.md, .bold))
                        Text(opt.symbol).font(.mono(FontSize.sm, .semibold)).opacity(0.7)
                    }
                    .multilineTextAlignment(.center)
                    .foregroundStyle(fg)
                    .padding(.vertical, Space.s3_5)
                    .padding(.horizontal, Space.s3)
                    // En az 60 pt, iç boşluk dahil (web min-height, border-box)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(RoundedRectangle(cornerRadius: Radius.lg).fill(bg))
                    .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(border, lineWidth: 1))
                    .shadow(color: glow, radius: 6)
                    .correctPulse(st == .correct, cornerRadius: Radius.lg)
                    .shake(st == .wrong)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(round.pending)
                .accessibilityAddTraits(st == .chosen ? .isSelected : [])
            }
        }
        .id(round.index)
    }

    // MARK: Akoru bas
    private var pianoArea: some View {
        VStack(spacing: Space.s2_5) {
            HStack(spacing: Space.s2) {
                Text("SEÇİLEN")
                    .font(.ui(FontSize.xs, .bold))
                    .tracking(em: 0.06, size: FontSize.xs)
                    .foregroundStyle(ThemeColor.textSubtle.color)
                HStack(spacing: Space.s1) {
                    if round.selectedKeys.isEmpty {
                        Text(round.emptyKeysText).font(.ui(FontSize.xs)).foregroundStyle(ThemeColor.textSubtle.color)
                    } else {
                        ForEach(round.selectedKeys, id: \.self) { k in
                            Text(k)
                                .font(.mono(FontSize.sm, .bold))
                                .foregroundStyle(ThemeColor.violetText.color)
                                .padding(.vertical, Space.s0_5)
                                .padding(.horizontal, Space.s2)
                                .background(Capsule().fill(PaletteColor.violet500.opacity(0.15)))
                                .overlay(Capsule().strokeBorder(PaletteColor.violet500.opacity(0.35), lineWidth: 1))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !round.selectedKeys.isEmpty && round.pending {
                    Button("✕ Temizle") { round.clearKeys() }
                        .font(.ui(FontSize.sm))
                        .foregroundStyle(ThemeColor.textSubtle.color)
                }
            }
            .padding(.vertical, Space.s2)
            .padding(.horizontal, Space.s3_5)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.fill.color))
            .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(ThemeColor.border.color, lineWidth: 1))
            // VoiceOver: "Seçilen: Do, Mi, Sol" tek öğe; Temizle düğmesi ayrı kalır
            .accessibilityElement(children: .combine)
            MultiPianoView(keys: round.pianoKeys, disabled: !round.pending, height: buildPianoHeight) { key in round.toggleKey(key.note) }
                .padding(.horizontal, Space.s0_5)
                .padding(.bottom, Space.s2)
        }
        .id(round.index)
    }

    // MARK: Alt çubuk
    private var bottomBar: some View {
        let active = !round.pending || round.canCheck
        return VStack(spacing: Space.s2_5) {
            Button { mainAction() } label: {
                Text(round.buttonTitle)
                    .font(.ui(FontSize.md, .heavy))
                    .tracking(em: -0.01, size: FontSize.md)
                    .foregroundStyle(active ? Brand.onPrimary.color : ThemeColor.textFaint.color)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 52)
                    .background {
                        if active {
                            CSSLinearGradient(.primaryFlat).clipShape(RoundedRectangle(cornerRadius: Radius.lg))
                        } else {
                            RoundedRectangle(cornerRadius: Radius.lg).fill(ThemeColor.fill.color)
                        }
                    }
                    .shadow(color: active ? PaletteColor.violet600.opacity(0.45) : .clear, radius: 10, y: 4)
            }
            .buttonStyle(.plain)
            .allowsHitTesting(active)
        }
        .padding(.top, Space.s2_5)
        .padding(.horizontal, Space.s4)
        .padding(.bottom, Space.s3)
        .background(.ultraThinMaterial)
        .background(ThemeColor.overlay.color)
        .overlay(alignment: .top) { ThemeColor.border.color.frame(height: 1) }
    }

    private func mainAction() {
        if round.pending {
            let correct = round.check(timeMs: elapsed)
            if let a = round.answerAnnouncement { Announce.post(a, high: true) }
            if correct {
                Haptics.success()
                let at = round.index
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(1500))
                    if round.index == at && !round.pending { advance() }
                }
            } else if round.state == .wrong {
                Haptics.error()
            }
        } else {
            advance()
        }
    }

    private func advance() {
        if let answers = round.advance() {
            model.completeSpecial(.chords, answers: answers)
        } else {
            shownAt = Date()
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(150))
                questionFocused = true
            }
        }
    }
}

/// Akor turunda 15 sn geri sayım halkası (web CountdownRing)
private struct CountdownRing: View {
    let seconds: Int
    let running: Bool
    let onTimeout: () -> Void
    @State private var started = Date()
    @State private var fired = false
    /// Cevap verilince sayaç olduğu yerde durur
    @State private var frozen: Int?

    var body: some View {
        TimelineView(.periodic(from: started, by: 1)) { tl in
            let rem = frozen ?? max(0, seconds - Int(tl.date.timeIntervalSince(started)))
            let pct = Double(rem) / Double(seconds)
            let col = (pct > 0.5 ? PaletteColor.green500 : pct > 0.25 ? PaletteColor.amber500 : PaletteColor.red500).color
            ZStack {
                Circle().stroke(ThemeColor.fillStrong.color, lineWidth: 4).frame(width: 40, height: 40)
                Circle()
                    .trim(from: 0, to: pct)
                    .stroke(col, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 40, height: 40)
                    .animation(.linear(duration: 1), value: rem)
                Text(verbatim: "\(rem)").font(.monoFixed(FontSize.sm, .heavy)).foregroundStyle(col)
            }
            .frame(width: 52, height: 52)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(AccessibilityText.timeLeft(rem))
            .onChange(of: running) { _, on in if !on && frozen == nil { frozen = rem } }
            .onChange(of: rem) { _, r in
                if running && AccessibilityText.announcesTime(r) { Announce.post("\(r)") }
                if r == 0 && running && !fired {
                    fired = true
                    onTimeout()
                }
            }
        }
    }
}
