// Reels için gerçek Android ekranlarından hareketli kayıt: uygulamayı Robolectric'te çalıştırır, gerçekten dokunur, her iki
// karede bir görüntü yazar (≈31 kare/sn) ve dokunuş yerlerini dokunus.txt'ye koyar. Uygulamaya girmez; kullanımı
// kayit.sh'de (solvato-android'in test klasörüne geçici kopyalanır).
package com.solvato.app

import androidx.activity.ComponentActivity
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.*
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import com.github.takahirom.roborazzi.ExperimentalRoborazziApi
import com.github.takahirom.roborazzi.RoborazziOptions
import com.github.takahirom.roborazzi.captureRoboImage
import com.github.takahirom.roborazzi.captureScreenRoboImage
import com.solvato.app.design.AppTypeSize
import com.solvato.app.design.SolvatoTheme
import com.solvato.app.design.TypeSizeLimit
import com.solvato.app.account.LocalAccount
import com.solvato.core.*
import java.io.File
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

@OptIn(ExperimentalRoborazziApi::class)
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(qualifiers = "w393dp-h852dp-xxhdpi")
class KayitAraci {
    @get:Rule val rule = createAndroidComposeRule<ComponentActivity>()
    private val opts = RoborazziOptions(recordOptions = RoborazziOptions.RecordOptions(resizeScale = 0.75))
    private lateinit var dir: String
    private var kare = 0
    private var compose = 0
    private var kayitta = true
    private var zaman = 0.0

    private fun ac(ad: String, m: AppModel) {
        dir = "build/kayit/$ad"
        File(dir).mkdirs()
        AudioOutput.disabled = true
        val state = ModelState(m)
        rule.mainClock.autoAdvance = false
        rule.setContent {
            CompositionLocalProvider(LocalModelState provides state, LocalAccount provides null) {
                SolvatoTheme(ThemeMode.light) { TypeSizeLimit(AppTypeSize.app) { AppRoot() } }
            }
        }
    }
    private fun gecikme(v: Double) = AudioOutput::class.java.getDeclaredField("latency").let { it.isAccessible = true; it.setDouble(AudioOutput, v) }
    private fun ilerle(n: Int) = repeat(n) {
        rule.waitForIdle()
        rule.mainClock.advanceTimeByFrame()
        // Ses saati burada durur (ses kapalı); gecikme eksi verilerek ekran saatiyle yürütülür
        zaman += 0.016
        gecikme(-zaman)
        if (kayitta && ++compose % 2 == 0) {
            val p = "$dir/%04d.png".format(kare++)
            val n2 = rule.onAllNodes(isRoot()).fetchSemanticsNodes().size
            if (n2 > 1) captureScreenRoboImage(p, roborazziOptions = opts) else rule.onRoot().captureRoboImage(p, roborazziOptions = opts)
        }
    }
    private fun gizli(n: Int) { kayitta = false; ilerle(n); kayitta = true }
    private fun yaz(o: Offset) = File("$dir/dokunus.txt").appendText("$kare ${(o.x * .75).toInt()} ${(o.y * .75).toInt()}\n")
    private fun dokun(s: SemanticsMatcher, eylem: Boolean = false) {
        val n = rule.onAllNodes(s).onFirst()
        yaz(n.fetchSemanticsNode().boundsInRoot.center)
        if (eylem) n.performSemanticsAction(SemanticsActions.OnClick) else n.performClick()
    }
    private fun var_(s: SemanticsMatcher) = rule.onAllNodes(s).fetchSemanticsNodes().isNotEmpty()
    private val dogru = hasTestTag("dogru-cevap") and hasClickAction()
    private val yanlis = hasClickAction() and !hasTestTag("dogru-cevap") and !hasContentDescription("Turdan çık") and
        !hasContentDescription("İpucu") and !hasContentDescription("Dinle")

    /** Sol anahtarı turu: üç doğru, bir yanlış, açıklama */
    @Test fun tur() {
        val m = scenarioModel("soru-nota")
        m.startQuiz(FilterCategory.treble)
        ac("tur", m)
        gizli(60)
        ilerle(16)
        repeat(3) { dokun(dogru); ilerle(70) }
        dokun(yanlis); ilerle(80)
    }
    @Test fun anasayfa() {
        ac("anasayfa", scenarioModel("pratik"))
        ilerle(50)
        dokun(labeled("Devam et"), true); ilerle(50)
    }
    @Test fun ogren() {
        ac("ogren", scenarioModel("calisma"))
        gizli(30)
        dokun(labeled("Öğren"), true); ilerle(24)
        dokun(labeled("Kolay hatırla: Sol anahtarı"), true); ilerle(36)
        dokun(labeled("Dinle"), true); ilerle(170)
    }
    @Test fun ritim() {
        val skor = scenarioModel("ritmi-tut").newRhythmRound().let { it.score to it.beat }
        ac("ritim", scenarioModel("ritmi-tut"))
        gizli(30)
        dokun(labeled("Ritmi Tut"), true); gizli(40)
        ilerle(6)
        val alan = rule.onRoot().fetchSemanticsNode().boundsInRoot
        val p = Offset(alan.width / 2, alan.height * 0.855f)
        yaz(p)
        val bas = zaman
        gecikme(0.0)
        // start() now=0 (duran saat) kullanır: ekran saati de sıfırdan başlasın
        zaman = 0.0
        rule.onAllNodes(labeled("Başla")).onFirst().performSemanticsAction(SemanticsActions.OnClick)
        val m0 = 0.15 + 4 * skor.second
        val anlar = RhythmTap.onsets(skor.first).map { m0 + it * skor.second }.toMutableList()
        File("$dir/ritim.txt").writeText("bpm ${60 / skor.second}\nskor ${skor.first}\nbaslangic_kare $kare\nanlar $anlar\n")
        val son = m0 + 4 * skor.second + 1.6
        while (zaman < son) {
            if (anlar.isNotEmpty() && zaman >= anlar[0] - 0.008) {
                anlar.removeAt(0)
                yaz(p)
                rule.onRoot().performTouchInput { down(p) }
                ilerle(3)
                rule.onRoot().performTouchInput { up() }
            } else ilerle(1)
        }
    }
    @Test fun duello() {
        ac("duello", scenarioModel("duello-oyun"))
        gizli(30)
        for (t in listOf("Oyunlar", "Akor düellosu", "Başlayalım")) { dokun(labeled(t), true); gizli(30) }
        ilerle(20)
        // Aynı tohumla kurulan eş model aynı soruları verir: doğru akorun adı oradan. Önce alttaki, sonra üstteki oyuncu
        val es = scenarioModel("duello-oyun")
        es.newDuel(es.settings.effectiveChordLevel).questions.take(3).forEachIndexed { i, q ->
            val ks = rule.onAllNodes(hasContentDescription("${q.chord.name} ${q.chord.symbol}"))
            val kutular = ks.fetchSemanticsNodes().map { it.boundsInRoot }
            val k = kutular.indices.sortedBy { kutular[it].top }.let { if (i == 1) it.first() else it.last() }
            yaz(kutular[k].center)
            ks[k].performSemanticsAction(SemanticsActions.OnClick)
            ilerle(140)
        }
    }
    @Test fun ilerleme() {
        ac("ilerleme", scenarioModel("ilerleme"))
        gizli(30)
        dokun(labeled("İlerleme"), true); ilerle(60)
        // Parmakla kare kare kaydırma: kayıtta akıcı görünür
        rule.onRoot().performTouchInput { down(Offset(width / 2f, height * 0.84f)) }
        repeat(36) { rule.onRoot().performTouchInput { moveBy(Offset(0f, -height * 0.0205f)) }; ilerle(1) }
        rule.onRoot().performTouchInput { up() }
        ilerle(70)
    }
    /** Hepsi doğru bitmiş tur: kutlama ve sonuç */
    @Test fun sonuc() = bitmis("sonuc")
    @Test fun kutlama() = bitmis("kutlama")
    private fun bitmis(ad: String) {
        val m = scenarioModel(ad)
        m.startQuiz(FilterCategory.all)
        val r = QuizRound(m.sessionQuestions, prefersPiano = m.settings.inputMode == InputMode.piano)
        var res: List<SessionResult>? = null
        while (res == null) { r.answer(r.question.correctAnswer, 2400); res = r.advance() }
        m.completeQuiz(res)
        ac(ad, m)
        ilerle(110)
        if (var_(labeled("Devam"))) { dokun(labeled("Devam"), true); ilerle(100) }
    }
    @Test fun kod() {
        ac("kod", scenarioModel("ogretmen-kodu"))
        gizli(30)
        for (t in listOf("Profil", "Öğretmen kodu")) { dokun(labeled(t), true); gizli(40) }
        ilerle(16)
        val kod = TeacherCode.encode(TeacherFlow.initialSetup(scenarioModel("ogretmen-kodu-uygulandi").settings))
        dokun(hasContentDescription("Öğretmen kodu") and hasClickAction()); ilerle(8)
        for (n in 1..7) { rule.onNode(hasSetTextAction() and isFocused()).performTextReplacement(kod.replace("-", "").take(n)); ilerle(6) }
        ilerle(8)
        dokun(labeled("Uygula"), true); ilerle(90)
    }
    /** Öğretmen kodu: fa anahtarında yalnız Do Re Mi (tek kare) */
    @Test fun ikianahtar() {
        ac("ikianahtar", scenarioModel("ogretmen-kodu-alt"))
        gizli(30)
        for (t in listOf("Profil", "Öğretmen kodu")) { rule.onAllNodes(labeled(t)).onFirst().performSemanticsAction(SemanticsActions.OnClick); gizli(40) }
        rule.onAllNodes(labeled("Do Re Mi"))[1].performSemanticsAction(SemanticsActions.OnClick); gizli(30)
        rule.onRoot().performTouchInput { down(Offset(width / 2f, height * 0.84f)) }
        repeat(30) { rule.onRoot().performTouchInput { moveBy(Offset(0f, -height * 0.02f)) }; gizli(1) }
        rule.onRoot().performTouchInput { up() }; gizli(40)
        ilerle(2)
    }
}
