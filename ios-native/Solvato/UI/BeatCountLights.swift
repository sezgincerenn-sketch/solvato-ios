// Metronom sayma ışıkları (1–4): o anki vuruş renkli ve biraz büyük. Ritmi Tut (RhythmTapScreen) ve Kelimelerle ritim
// dersindeki "Birlikte vur" (CityRhythmLesson) kullanır. VoiceOver'da okunmaz (tıklar zaten duyuluyor).
import SolvatoCore
import SwiftUI

struct BeatCountLights: View {
    let count: Int?
    var accent: PaletteColor = CategoryColor.rhythm.base

    var body: some View {
        HStack(spacing: Space.s3) {
            ForEach(1...4, id: \.self) { n in
                let on = count == n
                Text("\(n)")
                    .font(.monoFixed(FontSize.md, .heavy))
                    .foregroundStyle(on ? PaletteColor.white.color : ThemeColor.textMuted.color)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(on ? accent.color : ThemeColor.fillStrong.color))
                    .scaleEffect(on ? 1.15 : 1)
                    .animation(.linear(duration: 0.08), value: on)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}
