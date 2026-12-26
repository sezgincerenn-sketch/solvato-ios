// Kimliksiz kullanım sayımları servisi (docs/ozellikler/analitik.md): AppModel'in olaylarını telefondaki sıraya yazar,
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

    private var form: DeviceForm { UIDevice.current.userInterfaceIdiom == .pad ? .tablet : .phone }
    private func today(_ m: AppModel) -> String { m.now.clock.dayKey(m.now.date) }

    /// Uygulama açıldı: kayıt okunur (yoksa ilk kez: tanıtımı bitirmiş kullanıcı bildirim görecek), günlük sayımlar
    /// sıraya girer ve bekleyenler gönderilir. `testing`: UI test senaryosu, hiçbir şey kaydedilmez.
    func attach(_ m: AppModel, testing: Bool) {
        guard model == nil else { return }
        model = m
        live = !testing && AnalyticsConfig.serverBase != nil
        guard live else { return }
        state = m.startAnalytics()
        save()
        enabled = state.enabled
        needsNotice = state.needsNotice
        m.onTrack = { [weak self] e in self?.record(e) }
        opened()
    }

    /// Açılış ya da öne geliş
    func opened() {
        guard live, let model else { return }
        let size = UIApplication.shared.preferredContentSizeCategory
        state.opened(
            model.now,
            profile: AnalyticsProfile(
                xp: model.stats.totalPoints, app: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
                os: "ios-" + UIDevice.current.systemVersion, theme: model.themeMode, largeText: size > .large,
                voiceOver: UIAccessibility.isVoiceOverRunning, turkish: Locale.preferredLanguages.first?.hasPrefix("tr") ?? false))
        save()
        flush()
    }

    private func record(_ e: AnalyticsEvent) {
        guard live, let model else { return }
        state.record(e, day: today(model))
        if case let .onboardingEnd(end, _, _, _) = e {
            state.onboardingFinished(end)
            needsNotice = state.needsNotice
        }
        save()
        // Tanıtım bitince (kullanıcı anahtarı gördü) bekleyen adımlar gider
        if case .onboardingEnd = e { flush() }
    }

    private func save() { model?.persistence.save(state) }

    /// Tanıtımdaki kart ya da Ayarlar satırı. Kapatınca bekleyenler silinir; daha önce gönderime izin
    /// verilmişse yalnız son olay (`analytics_off`) gider.
    func setEnabled(_ on: Bool) {
        enabled = on
        guard live, let model else { return }
        let last = state.setEnabled(on, day: today(model))
        save()
        if let last { Task { [form] in _ = await AnalyticsNetwork.send(AnalyticsState.body(last, form: form)) } }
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
            while !Task.isCancelled, let batch = state.batch {
                guard await AnalyticsNetwork.send(AnalyticsState.body(batch.events, form: form)) == .done else { break }
                state.acknowledge(batch)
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
