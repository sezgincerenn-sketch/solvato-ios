#!/usr/bin/env python3
# Native iOS güvenlik denetimi (0.8, docs/ozellikler/erisilebilirlik-ipad.md §5). Her ios-native gönderiminde
# .github/workflows/native-ekranlar.yml koşar; bir kural bozulursa hata koduyla biter (iş kırmızı olur).
#   python3 scripts/native-guvenlik.py                 # kaynak: ağ API'leri, dış adresler, bağımlılıklar, gizlilik bildirimi
#   python3 scripts/native-guvenlik.py --paket X.app   # derlenmiş paket: ATS gevşetmesi yok, gizlilik bildirimi pakette
# Kurallar: ağ isteği yalnız hesap kodunda (Solvato/Account/AccountNetwork.swift), anonim kullanım verisinde
# (Solvato/Analytics/AnalyticsNetwork.swift) ve Bize yaz formunda (Solvato/Support/SupportNetwork.swift; adresi
# AnalyticsConfig.serverBase'den alır, kullanici-testi-revize-2.md §4), yalnız kendi sunucumuza (AccountConfig.serverBase,
# AnalyticsConfig.serverBase: `https://…workers.dev`; docs/ozellikler/hesap.md, analitik.md); Google'ın giriş sayfası yalnız sistemin
# güvenli penceresinde açılır. Misafirde hiç istek yok. App Store bağlantısı ve meydan okuma bağlantısı yalnız
# paylaşılan metnin içinde (AppStoreLink.swift, ChallengeLink.swift); üçüncü taraf kod yok (yalnız SolvatoCore); gizlilik bildirimi yalnız kullanılan API'leri beyan eder.
import plistlib
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NATIVE = ROOT / "ios-native"
# Widget uzantısı (widget.md) ve uygulamayla ortak dosyalar da taranır: ağ isteği yok
SOURCES = [NATIVE / "Solvato", NATIVE / "SolvatoCore" / "Sources", NATIVE / "SolvatoWidget", NATIVE / "Shared"]

# Ağ isteği yapabilen ya da dışarıyı açan API'ler
FORBIDDEN = [
    (r"\bURLSession\b", "URLSession"),
    (r"\bNSURLConnection\b", "NSURLConnection"),
    (r"^\s*import\s+(Network|WebKit|SafariServices|CFNetwork)\b", "ağ/web çatısı"),
    (r"\bWKWebView\b", "WKWebView"),
    (r"\bSFSafariViewController\b", "SFSafariViewController"),
    (r"\bopenURL\b", "openURL"),
    (r"UIApplication\.shared\.open\(", "UIApplication.open"),
    (r"(?<![A-Za-z])Link\([^)]*destination:", "SwiftUI Link"),
    (r"\bData\(contentsOf:\s*URL\(string:", "uzak adresten veri"),
]
# Ağ isteği yapan API'lere yalnız bu dosyalarda izin var (hesap ve kullanım verisi: kendi sunucumuz)
NETWORK_ALLOWED = {
    "Solvato/Account/AccountNetwork.swift": {"URLSession"},
    "Solvato/Analytics/AnalyticsNetwork.swift": {"URLSession"},
    "Solvato/Support/SupportNetwork.swift": {"URLSession"},
}
# Dış adres yalnız burada: paylaşım metnine giren App Store bağlantısı; hesapta kendi sunucumuz ve Google'ın giriş sayfası
SERVER_URL = r"https://[a-z0-9-]+(\.[a-z0-9-]+)*\.workers\.dev"
URL_ALLOWED = {
    "SolvatoCore/Sources/SolvatoCore/Logic/AppStoreLink.swift": [r"https://apps\.apple\.com/"],
    "SolvatoCore/Sources/SolvatoCore/App/Account.swift": [SERVER_URL + r"$", r"https://accounts\.google\.com/o/oauth2/v2/auth$"],
    "SolvatoCore/Sources/SolvatoCore/App/Analytics.swift": [SERVER_URL + r"$"],
    # Meydan okuma bağlantısı (meydan-okuma-baglantisi.md): yalnız paylaşılan metnin son satırı, uygulama istek atmaz
    "SolvatoCore/Sources/SolvatoCore/Logic/ChallengeLink.swift": [SERVER_URL + r"$"],
}
# Gizlilik bildirimindeki "required reason API" beyanları: tür → gerekçe
PRIVACY_APIS = {
    "NSPrivacyAccessedAPICategoryUserDefaults": ["CA92.1"],
    "NSPrivacyAccessedAPICategorySystemBootTime": ["35F9.1"],
}

# Toplanan veri türleri → (amaçlar, kullanıcıya bağlı mı). Hesap (hesap.md): kimlik ve ilerleme, bağlı, yalnız
# uygulamanın çalışması için. Kullanım verisi (analitik.md): olaylar ve rastgele cihaz kimliği, bağlı değil, analitik.
# Bize yaz (kullanici-testi-revize-2.md §4): mesaj (Customer Support) ve isteğe bağlı e-posta (Email Address), e-posta
# kişiyi tanıttığı için bağlı sayılır, yalnız cevap vermek için (App Functionality). Hiçbiri takip için değil.
COLLECTED = {
    "NSPrivacyCollectedDataTypeUserID": (["NSPrivacyCollectedDataTypePurposeAppFunctionality"], True),
    "NSPrivacyCollectedDataTypeOtherUserContent": (["NSPrivacyCollectedDataTypePurposeAppFunctionality"], True),
    "NSPrivacyCollectedDataTypeProductInteraction": (["NSPrivacyCollectedDataTypePurposeAnalytics"], False),
    "NSPrivacyCollectedDataTypeDeviceID": (["NSPrivacyCollectedDataTypePurposeAnalytics"], False),
    "NSPrivacyCollectedDataTypeEmailAddress": (["NSPrivacyCollectedDataTypePurposeAppFunctionality"], True),
    "NSPrivacyCollectedDataTypeCustomerSupport": (["NSPrivacyCollectedDataTypePurposeAppFunctionality"], True),
}

# Widget uzantısı (widget.md): veri toplamaz, required reason API kullanmaz
WIDGET_APIS: dict = {}

errors: list[str] = []


def strip_comment(line: str) -> str:
    """Satır sonu yorumunu atar (metin içindeki // korunur)"""
    out, in_str, i = [], False, 0
    while i < len(line):
        c = line[i]
        if c == '"' and (i == 0 or line[i - 1] != "\\"):
            in_str = not in_str
        if not in_str and line.startswith("//", i):
            break
        out.append(c)
        i += 1
    return "".join(out)


def check_sources() -> None:
    files = [p for d in SOURCES for p in d.rglob("*.swift")]
    for p in files:
        rel = str(p.relative_to(NATIVE))
        for n, raw in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            line = strip_comment(raw)
            for pat, name in FORBIDDEN:
                if re.search(pat, line) and name not in NETWORK_ALLOWED.get(rel, set()):
                    errors.append(f"{rel}:{n}: {name} kullanılmamalı: {raw.strip()}")
            for url in re.findall(r"https?://[^\s\"\\)]+", line):
                if not any(re.match(a, url) for a in URL_ALLOWED.get(rel, [])):
                    errors.append(f"{rel}:{n}: dış adres: {url}")
    # Sunucu adresi girildiyse yalnız https ve workers.dev
    bases = []
    for name in ["Account.swift", "Analytics.swift"]:
        src = (NATIVE / "SolvatoCore/Sources/SolvatoCore/App" / name).read_text(encoding="utf-8")
        m = re.search(r"serverBase: String\? = (.+)$", src, re.M)
        base = m.group(1).strip() if m else "?"
        if base != "nil" and not re.fullmatch('"' + SERVER_URL + '"', base):
            errors.append(f"{name}: sunucu adresi yalnız https://…workers.dev olabilir: {base}")
        bases.append(base)
    print(f"Kaynak taraması: {len(files)} Swift dosyası · ağ isteği yalnız {sorted(NETWORK_ALLOWED)} · sunucu: {bases}")


def check_dependencies() -> None:
    # project.yml: packages altında yalnız SolvatoCore; ATS ayarı yok
    yml = (NATIVE / "project.yml").read_text(encoding="utf-8")
    if "NSAppTransportSecurity" in yml:
        errors.append("project.yml: NSAppTransportSecurity (ATS gevşetmesi) olmamalı")
    m = re.search(r"^packages:\n((?:[ \t]+.*\n|\n)*)", yml, re.M)
    pkgs = re.findall(r"^  ([A-Za-z0-9_-]+):", m.group(1), re.M) if m else []
    if pkgs != ["SolvatoCore"]:
        errors.append(f"project.yml: paketler yalnız SolvatoCore olmalı, bulunan: {pkgs}")
    if re.search(r"\b(url|github|gitlab)\s*:", m.group(1) if m else ""):
        errors.append("project.yml: uzak paket adresi olmamalı")
    # SolvatoCore'un bağımlılığı yok
    pkg = (NATIVE / "SolvatoCore" / "Package.swift").read_text(encoding="utf-8")
    if ".package(" in pkg:
        errors.append("SolvatoCore/Package.swift: dış paket bağımlılığı olmamalı")
    # Package.resolved varsa boş olmalı
    for r in NATIVE.rglob("Package.resolved"):
        if ".build" in r.parts:
            continue
        if '"identity"' in r.read_text(encoding="utf-8") or '"package"' in r.read_text(encoding="utf-8"):
            errors.append(f"{r.relative_to(ROOT)}: üçüncü taraf paket sabitlenmiş")
    print(f"Bağımlılıklar: {pkgs}")


def check_privacy(data: bytes, where: str, expected_collected: dict | None = None) -> None:
    p = plistlib.loads(data)
    if p.get("NSPrivacyTracking") is not False:
        errors.append(f"{where}: NSPrivacyTracking false olmalı")
    if p.get("NSPrivacyTrackingDomains"):
        errors.append(f"{where}: izleme alanı olmamalı")
    collected = {}
    for d in p.get("NSPrivacyCollectedDataTypes", []):
        t = d.get("NSPrivacyCollectedDataType")
        collected[t] = (d.get("NSPrivacyCollectedDataTypePurposes"), d.get("NSPrivacyCollectedDataTypeLinked"))
        if d.get("NSPrivacyCollectedDataTypeTracking") is not False:
            errors.append(f"{where}: {t} takip için kullanılmamalı")
    expected = COLLECTED if expected_collected is None else expected_collected
    if collected != expected:
        errors.append(f"{where}: toplanan veri türleri {collected}, beklenen {expected}")
    apis = {a.get("NSPrivacyAccessedAPIType"): a.get("NSPrivacyAccessedAPITypeReasons") for a in p.get("NSPrivacyAccessedAPITypes", [])}
    expected_apis = PRIVACY_APIS if expected_collected is None else WIDGET_APIS
    if apis != expected_apis:
        errors.append(f"{where}: beyan edilen API'ler {apis}, beklenen {expected_apis}")
    print(f"Gizlilik bildirimi ({where}): {sorted(apis)}")


def plist_bytes(path: Path) -> bytes:
    """İkili plist'i de okur (macOS'ta plutil, değilse doğrudan)"""
    data = path.read_bytes()
    try:
        plistlib.loads(data)
        return data
    except Exception:
        return subprocess.run(["plutil", "-convert", "xml1", "-o", "-", str(path)], check=True, capture_output=True).stdout


def check_bundle(app: Path) -> None:
    info = plistlib.loads(plist_bytes(app / "Info.plist"))
    ats = info.get("NSAppTransportSecurity")
    if ats:
        errors.append(f"{app.name}/Info.plist: NSAppTransportSecurity olmamalı: {ats}")
    manifest = app / "PrivacyInfo.xcprivacy"
    if not manifest.exists():
        errors.append(f"{app.name}: PrivacyInfo.xcprivacy pakette yok")
    else:
        check_privacy(plist_bytes(manifest), f"{app.name}/PrivacyInfo.xcprivacy")
    # Widget uzantısı (PlugIns/*.appex): kendi gizlilik bildirimi, veri toplamaz
    for appex in sorted((app / "PlugIns").glob("*.appex")) if (app / "PlugIns").exists() else []:
        m = appex / "PrivacyInfo.xcprivacy"
        if not m.exists():
            errors.append(f"{appex.name}: PrivacyInfo.xcprivacy pakette yok")
        else:
            check_privacy(plist_bytes(m), f"{appex.name}/PrivacyInfo.xcprivacy", {})
    # Paketin içindeki çerçeveler: yalnız Swift çalışma kitaplıkları olabilir (üçüncü taraf çerçeve yok)
    fw = app / "Frameworks"
    extra = [f.name for f in fw.iterdir() if not f.name.startswith("libswift") and not f.name.startswith("libXCTest")] if fw.exists() else []
    if extra:
        errors.append(f"{app.name}/Frameworks: beklenmeyen çerçeve: {extra}")
    print(f"Paket: {app.name} · ATS {'var' if ats else 'yok'} · çerçeveler: {extra or 'yok'}")


def main() -> int:
    if len(sys.argv) >= 3 and sys.argv[1] == "--paket":
        check_bundle(Path(sys.argv[2]))
    else:
        check_sources()
        check_dependencies()
        check_privacy((NATIVE / "Solvato" / "PrivacyInfo.xcprivacy").read_bytes(), "Solvato/PrivacyInfo.xcprivacy")
        check_privacy((NATIVE / "SolvatoWidget" / "PrivacyInfo.xcprivacy").read_bytes(), "SolvatoWidget/PrivacyInfo.xcprivacy", {})
    if errors:
        print("\nGÜVENLİK DENETİMİ BAŞARISIZ:")
        for e in errors:
            print("  - " + e)
        return 1
    print("Güvenlik denetimi: sorun yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
