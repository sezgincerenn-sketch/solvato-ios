// Ayarlar › Çalışılacak notalar (docs/ozellikler/ayarlar.md, ogretmen-kodu-2.md): sol ve fa anahtarı için ayrı nota
// listeleri (en az 3) ve hazır seçimler; anahtar seçimine göre bölüm görünür, altında açıklama. Seçim ayarlara hemen
// yazılır. Nota seçici NotesPicker (SettingsScreen.swift).
import SolvatoCore
import SwiftUI

struct NotesSettingsScreen: View {
    let model: AppModel

    var body: some View {
        let s = model.settings
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s6) {
                // Anahtar seçimine göre sol, fa ya da ikisi; her bölüm kendi listesini değiştirir (ogretmen-kodu-2.md)
                ForEach(SettingsText.notesSections(s.clef), id: \.title) { section in
                    let notes = s.notes(for: section.clef)
                    VStack(alignment: .leading, spacing: Space.s3) {
                        Text(section.title)
                            .font(.ui(FontSize.sm, .semibold))
                            .foregroundStyle(ThemeColor.textSecondary.color)
                            .accessibilityAddTraits(.isHeader)
                        NotesPicker(value: notes) { next in
                            if section.clef == .bass { model.settings.notesBass = next } else { model.settings.notes = next }
                        }
                        Text(SettingsText.notesSummary(notes))
                            .font(.ui(FontSize.sm))
                            .foregroundStyle(ThemeColor.textMuted.color)
                            .lineHeight(1.5, size: FontSize.sm)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, Space.s5)
            .padding(.top, Space.s2)
            .padding(.bottom, Space.s8)
        }
        .scrollIndicators(.hidden)
        .background(ThemeColor.bg.color)
    }
}
