// Akor düellosu: kurulum (iki isim, akor seviyesi, Başlayalım; Apple'ın gezinme çubuğu ve geri düğmesiyle) → oyun (ekran ikiye bölünür, üst yarı karşıdaki
// oyuncu için 180° ters; her yarıda akor ve şıklar) → sonuç (kazanan, skor, Çık / Rövanş). Web
// src/screens/ChordDuel.tsx. Oyun ve sonuçta gezinme çubuğu gizli (geri hareketi de kapanır); oyunda sol kenardan
// kaydırınca ✕ gibi çıkış onayı (gezinme-cubugu.md). Kurallar SolvatoCore DuelGame'de (sorular web'le altın tabloyla aynı). Doğruda "ting" ve başarı, yanlışta "dum" ve hata titreşimi.
import SolvatoCore
import SwiftUI

struct ChordDuelScreen: View {
    let model: AppModel
    /// Kutulara yazılan adlar (boş gelir); oyunda boş olanın yerine varsayılan ad
    @State private var typed = ["", ""]
    private var names: [String] { DuelGame.playerNames(typed) }
    @State private var level: Int
    @State private var game: DuelGame?
    @State private var confirmExit = false

    init(model: AppModel) {
        self.model = model
        _level = State(initialValue: model.settings.effectiveChordLevel)
    }

    var body: some View {
        ZStack {
            ThemeColor.bg.color.ignoresSafeArea()
            if let g = game {
                if g.finished { result(g) } else { play(g) }
            } else {
                setup
            }
            if confirmExit, let g = game {
                exitDialog(g)
            }
        }
        // ✕ ve kenardan kaydırma: bir şıkka basıldıysa onay açar (yoksa AppModel.exitRound sormadan çıkar), onay açıkken "Devam et" gibi kapatır; kurulumda geri döner; sonuçta bir şey
        // yapmaz (web: sonuç ekranında data-back yok)
        .toolbar(game == nil ? .visible : .hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(game != nil)
        .onChange(of: game?.hasAnswers ?? false, initial: true) { _, a in model.roundHasAnswers = a }
        .onChange(of: game?.index ?? 0, initial: true) { _, n in model.roundAnswered = n }
        // Düello bitti: kullanım olayı (analitik.md)
        .onChange(of: game?.finished ?? false) { _, done in
            if done, let g = game { model.trackDuelEnd(level: level, questions: g.questions.count, correct: g.scores.reduce(0, +)) }
        }
        .onChange(of: model.exitRequest) { _, _ in
            if confirmExit {
                confirmExit = false
            } else if let g = game {
                if !g.finished { confirmExit = true }
            } else {
                model.back()
            }
        }
    }

    private func start() {
        game = model.newDuel(level: level)
    }

    // MARK: Kurulum
    private var setup: some View {
        VStack(alignment: .leading, spacing: Space.s3_5) {
            Text(DuelGame.intro)
                .font(.ui(FontSize.sm))
                .foregroundStyle(ThemeColor.textMuted.color)
                .lineHeight(1.5, size: FontSize.sm)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(0..<2, id: \.self) { i in
                TextField(
                    "", text: Binding(get: { typed[i] }, set: { typed[i] = String($0.prefix(DuelGame.nameLimit)) }),
                    prompt: Text(DuelGame.defaultNames[i]).foregroundStyle(ThemeColor.textFaint.color))
                    .font(.ui(FontSize.md))
                    .lineHeight(1.5, size: FontSize.md)
                    .foregroundStyle(ThemeColor.text.color)
                    .autocorrectionDisabled()
                    .accessibilityLabel("\(i + 1). oyuncunun adı")
                    .padding(.vertical, Space.s3_5)
                    .padding(.horizontal, Space.s4)
                    .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.fillStrong.color))
                    .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(DuelGame.colors[i].color, lineWidth: 1.5))
            }
            Text("Akor seviyesi").font(.ui(FontSize.md, .semibold)).foregroundStyle(ThemeColor.text.color).padding(.top, Space.s1_5)
            Segmented(value: level, options: (1...4).map { ($0, Chords.levelLabels[$0]!) }, columns: 4, size: .sm) { level = $0 }
            Spacer(minLength: 0)
            Button(action: start) {
                Text("Başlayalım")
                    .font(.ui(FontSize.md, .bold))
                    .lineHeight(1.5, size: FontSize.md)
                    .foregroundStyle(Brand.onPrimary.color)
                    .frame(maxWidth: .infinity)
                    .padding(Space.s4)
                    .background(CSSLinearGradient(.primaryFlat).clipShape(RoundedRectangle(cornerRadius: Radius.lg)))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, Space.s2)
        .padding(.horizontal, Space.s5)
        .padding(.bottom, Space.s6)
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: Oyun
    private func play(_ g: DuelGame) -> some View {
        let q = g.current!
        return VStack(spacing: 0) {
            DuelHalf(q: q, name: names[1], score: g.scores[1], color: DuelGame.colors[1], flipped: true, locked: g.locked[1], reveal: g.reveal, picked: g.picked[1]) {
                pick(1, $0)
            }
            // VoiceOver: iki oyuncunun alanı ayrı gruplar
            .accessibilityElement(children: .contain)
            .accessibilityLabel("2. oyuncu")
            HStack {
                RoundCloseButton { model.exitRound() }
                Spacer(minLength: 0)
                Text(g.counter).font(.mono(FontSize.xs, .bold)).foregroundStyle(ThemeColor.textMuted.color)
                Spacer(minLength: 0)
                Color.clear.frame(width: Touch.min, height: 1)
            }
            .padding(.vertical, Space.s1)
            .padding(.horizontal, Space.s3_5)
            .background(ThemeColor.fill.color)
            DuelHalf(q: q, name: names[0], score: g.scores[0], color: DuelGame.colors[0], flipped: false, locked: g.locked[0], reveal: g.reveal, picked: g.picked[0]) {
                pick(0, $0)
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("1. oyuncu")
        }
        .simultaneousGesture(edgeExit)
    }

    /// Sol kenardan sağa kaydırıp bırakınca ✕ gibi: cevap verildiyse onay, yoksa sormadan çıkış (R34)
    private var edgeExit: some Gesture {
        DragGesture(minimumDistance: 10).onEnded { g in
            guard g.startLocation.x <= AppRoot.edge, !model.overlayOpen else { return }
            let dx = g.translation.width
            guard dx > abs(g.translation.height), dx > 120 || (g.predictedEndTranslation.width - dx > 120 && dx > 40) else { return }
            model.exitRound()
        }
    }

    private func pick(_ p: Int, _ id: String) {
        guard var g = game else { return }
        let r = g.pick(p, id)
        game = g
        switch r {
        case .correct:
            Sound.play(Sounds.correctChime)
            Haptics.success()
        case .wrong, .bothWrong:
            Sound.play(Sounds.wrongBuzz)
            Haptics.error()
        case .ignored: break
        }
        guard r == .correct || r == .bothWrong else { return }
        let at = g.index
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(DuelGame.revealDelay))
            guard var cur = game, cur.index == at, cur.reveal else { return }
            cur.advance()
            game = cur
        }
    }

    // MARK: Sonuç
    private func result(_ g: DuelGame) -> some View {
        VStack(spacing: Space.s2_5) {
            Text("Düello bitti").font(.ui(FontSize.md)).foregroundStyle(ThemeColor.textMuted.color)
            Text(g.resultTitle(names: names))
                .font(.ui(FontSize.xxl, .heavy))
                .foregroundStyle(g.winner.map { DuelGame.colors[$0].color } ?? ThemeColor.text.color)
                .multilineTextAlignment(.center)
            Text(g.scoreText).font(.mono(FontSize.xl, .heavy)).foregroundStyle(ThemeColor.text.color)
            HStack(spacing: Space.s2_5) {
                Button { model.back() } label: {
                    Text("Çık").font(.ui(FontSize.md, .bold)).lineHeight(1.5, size: FontSize.md).foregroundStyle(ThemeColor.textSecondary.color)
                        .frame(maxWidth: .infinity).padding(Space.s3_5)
                        .background(RoundedRectangle(cornerRadius: Radius.md).fill(ThemeColor.fillStrong.color))
                        .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(ThemeColor.border.color, lineWidth: 1))
                }
                Button(action: start) {
                    Text("Rövanş").font(.ui(FontSize.md, .bold)).lineHeight(1.5, size: FontSize.md).foregroundStyle(Brand.onPrimary.color)
                        .frame(maxWidth: .infinity).padding(Space.s3_5)
                        .background(CSSLinearGradient(.primaryFlat).clipShape(RoundedRectangle(cornerRadius: Radius.md)))
                }
            }
            .buttonStyle(.plain)
            .frame(maxWidth: 320)
            .padding(.top, Space.s4)
        }
        .padding(Space.s6)
    }

    private func exitDialog(_ g: DuelGame) -> some View {
        ZStack {
            ThemeColor.scrim.color.ignoresSafeArea().onTapGesture {}
            VStack(spacing: 0) {
                Text("Düellodan çıkılsın mı?").font(.ui(FontSize.lg, .heavy)).foregroundStyle(ThemeColor.text.color)
                Text(g.exitText)
                    .font(.ui(FontSize.sm))
                    .foregroundStyle(ThemeColor.textMuted.color)
                    .multilineTextAlignment(.center)
                    .padding(.top, Space.s1_5)
                    .padding(.bottom, Space.s4)
                HStack(spacing: Space.s2_5) {
                    AppButton("Devam et", block: true) {
                        confirmExit = false
                        model.stayInRound()
                    }
                    AppButton("Çık", variant: .secondary, block: true) { model.back() }
                }
            }
            .padding(Space.s5)
            .frame(maxWidth: 340)
            .background(RoundedRectangle(cornerRadius: Radius.lg).fill(ThemeColor.surface.color))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).strokeBorder(ThemeColor.border.color, lineWidth: 1))
            .popInOnAppear()
            .padding(Space.s6)
            // Kap adlı bir grup; içindeki düğmeler ayrı ayrı erişilebilir kalır
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityLabel("Düellodan çık")
        }
    }
}

/// Bir oyuncunun yarısı: alttaki oyuncu açık mor zeminde (üstteki düz), ad ve skor, akor (porte ya da basılı tuşlar), 2×2 şık
private struct DuelHalf: View {
    let q: DuelQuestion
    let name: String
    let score: Int
    let color: PaletteColor
    let flipped: Bool
    let locked: Bool
    let reveal: Bool
    let picked: String?
    let onPick: (String) -> Void

    var body: some View {
        VStack(spacing: Space.s2) {
            HStack {
                Text(name).font(.ui(FontSize.md, .heavy)).foregroundStyle(color.color)
                Spacer(minLength: 0)
                Text("\(score)").font(.mono(FontSize.xl, .heavy)).foregroundStyle(ThemeColor.text.color)
            }
            ZStack {
                ThemeColor.bg.color
                if q.type == .staff {
                    ChordStaffView(chord: q.chord, color: .color((reveal ? PaletteColor.green500 : .violet500).rgba), maxWidth: 230)
                } else {
                    MultiPianoView(
                        keys: Piano.multiKeys(selected: [], correctKeys: [], showResult: false, lit: Chords.litKeys(q.chord)), disabled: true
                    ) { _ in }
                    .padding(.top, Space.s1)
                    .padding(.horizontal, Space.s1_5)
                    .padding(.bottom, Space.s4)
                    .scaleEffect(0.92)
                }
            }
            .frame(maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: Radius.md))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Space.s1_5), GridItem(.flexible(), spacing: Space.s1_5)], spacing: Space.s1_5) {
                ForEach(q.options, id: \.id) { o in option(o) }
            }
        }
        .padding(.vertical, Space.s2_5)
        .padding(.horizontal, Space.s3_5)
        // İki oyuncunun alanı göz ucuyla ayrışsın (Ceren, 2 Aralık): alttaki oyuncu (1.) açık mor zeminde, üstteki
        // ekranın kendi zemininde
        .background(flipped ? Color.clear : PaletteColor.violet500.opacity(0.14))
        .overlay(alignment: flipped ? .bottom : .top) { color.color.frame(height: 3) }
        .rotationEffect(.degrees(flipped ? 180 : 0))
        .frame(maxHeight: .infinity)
    }

    private func option(_ o: Chord) -> some View {
        let correct = o.id == q.chord.id
        let mine = picked == o.id
        let bg: Color = reveal && correct ? PaletteColor.green500.opacity(0.18) : mine ? PaletteColor.red500.opacity(0.15) : ThemeColor.fill.color
        let bd: Color = reveal && correct ? PaletteColor.green500.color : mine ? PaletteColor.red500.color : ThemeColor.border.color
        return Button { onPick(o.id) } label: {
            VStack(spacing: 0) {
                Text(o.name).font(.ui(FontSize.sm, .bold))
                Text(o.symbol).font(.mono(FontSize.xs)).opacity(0.7)
            }
            .foregroundStyle(ThemeColor.textSoft.color)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Space.s2_5)
            .padding(.horizontal, Space.s1_5)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(bg))
            .overlay(RoundedRectangle(cornerRadius: Radius.md).strokeBorder(bd, lineWidth: 1))
            .opacity(locked && !reveal ? 0.45 : 1)
        }
        .buttonStyle(.plain)
        .disabled(locked || reveal)
        .accessibilityLabel("\(o.name) \(o.symbol)")
    }
}
