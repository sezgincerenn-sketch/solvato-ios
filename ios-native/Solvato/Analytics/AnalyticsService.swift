// Anonim kullanım analitiği servisi (docs/ozellikler/analitik.md): AppModel'in olaylarını telefondaki sıraya yazar,
// uygulama açılınca ve arka plana geçerken toplu gönderir, anahtarı açıp kapatır, güncellemeyle gelen kullanıcıya Ana
// sayfada bir kez bildirim gösterir. Kurallar SolvatoCore AnalyticsState'te; ağ AnalyticsNetwork'te. AppRoot kurar,
// ekranlar ortamdan okur (tanıtımdaki Gizlilik kartı, Ayarlar › Diğer). UI testlerinde hiçbir şey kaydedilmez, gitmez.
import Foundation
import Observation
import SolvatoCore
import UIKit

@MainActor @Observable
final class AnalyticsService {
    /// "Kullanım verisi paylaş"
    private(set) var enabled = true
    /// Güncellemeyle gelen kullanıcıya Ana sayfa bildirimi bekliyor
    private(set) var needsNotice = false
    /// Ana sayfa bildirimi (iki satıra sığar, 5 sn)
    let toast = ToastModel(duration: 5)

    @ObservationIgnored private var state = AnalyticsState()
    @ObservationIgnored private var model: AppModel?
    /// Gerçek kullanım (UI testi değil, sunucu adresi var)
    @ObservationIgnored private var live = false
    @ObservationIgnored private var sending = false
    @ObservationIgnored private var background = UIBackgroundTaskIdentifier.invalid

    private var context: AnalyticsContext {
        AnalyticsContext(
            version: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
            form: UIDevice.current.userInterfaceIdiom == .pad ? .tablet : .phone)
    }

    /// Uygulama açıldı: kayıt okunur (yoksa ilk kez: tanıtımı bitirmiş kullanıcı bildirim görecek), `open` olayı
    /// sıraya girer ve bekleyenler gönderilir. `testing`: UI test senaryosu, hiçbir şey kaydedilmez.
    func attach(_ m: AppModel, testing: Bool) {
        guard model == nil else { return }
        model = m
        live = !testing && AnalyticsConfig.serverBase != nil
        guard live else { return }
        let loaded = m.persistence.loadAnalytics()
        state = loaded ?? .initial(onboarded: m.settings.onboarded)
        if loaded == nil { save() }
        enabled = state.enabled
        needsNotice = state.needsNotice
        m.onTrack = { [weak self] e in self?.record(e) }
        opened()
    }

    /// Açılış ya da öne geliş
    func opened() {
        guard live, let model else { return }
        let size = UIApplication.shared.preferredContentSizeCategory
        record(
            .open(
                ios: UIDevice.current.systemVersion, theme: model.themeMode, largeText: size > .large,
                voiceOver: UIAccessibility.isVoiceOverRunning, turkish: Locale.preferredLanguages.first?.hasPrefix("tr") ?? false,
                xp: model.stats.totalPoints))
        flush()
    }

    private func record(_ e: AnalyticsEvent) {
        guard live, let model else { return }
        let now = model.now
        state.record(e, at: Date(), day: now.clock.dayKey(now.date), context: context)
        if case let .onboardingEnd(end, _, _, _) = e {
            state.onboardingFinished(end)
            needsNotice = state.needsNotice
        }
        save()
        // Tanıtım bitince (kullanıcı anahtarı gördü) bekleyen adımlar gider
        if case .onboardingEnd = e { flush() }
    }

    private func save() { model?.persistence.save(state) }

    /// Tanıtımdaki kart ya da Ayarlar satırı. Kapatınca bekleyenler ve kimlik silinir; daha önce gönderime izin
    /// verilmişse yalnız son olay (`analytics_off`) gider.
    func setEnabled(_ on: Bool) {
        enabled = on
        guard live else { return }
        let last = state.setEnabled(on, at: Date(), context: context)
        save()
        if let last { Task { _ = await AnalyticsNetwork.send(AnalyticsState.body(last)) } }
    }

    /// Güncellemeyle gelen kullanıcı Ana sayfaya geldi: bir kez kısa bildirim; ancak bundan sonra gönderilir
    func showNotice() {
        guard live, needsNotice else { return }
        toast.show(AnalyticsText.notice)
        // VoiceOver da duyursun: bildirim duyulmadan gönderim başlamasın
        UIAccessibility.post(notification: .announcement, argument: AnalyticsText.notice)
        state.noticeShown()
        needsNotice = false
        save()
        flush()
    }

    /// Bekleyen olaylar partiler hâlinde gönderilir (aynı anda tek gönderim). Arka plana geçerken de çağrılır; sistem
    /// gönderimin bitmesi için kısa süre tanır.
    func flush() {
        guard live, !sending, state.batch != nil else { return }
        sending = true
        // Arka planda süre biterse gönderim kesilir (sıra kalır, sonraki açılışta gider)
        let task = Task {
            while !Task.isCancelled, let batch = state.batch, let device = batch.first?["device"]?.string,
                let last = batch.last?["seq"]?.int
            {
                guard await AnalyticsNetwork.send(AnalyticsState.body(batch)) == .done else { break }
                state.acknowledge(through: last, device: device)
                save()
            }
            sending = false
            endBackground()
        }
        background = UIApplication.shared.beginBackgroundTask(withName: "analytics") { [weak self] in
            MainActor.assumeIsolated {
                task.cancel()
                self?.endBackground()
            }
        }
    }

    private func endBackground() {
        guard background != .invalid else { return }
        UIApplication.shared.endBackgroundTask(background)
        background = .invalid
    }
}
