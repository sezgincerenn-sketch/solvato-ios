# Aylık durum: sunucudaki kimliksiz günlük toplamlardan (D1 "solvato", `counts` tablosu; docs/ozellikler/
# veri-kullanici-hesabinda.md) her ay için kurulum, haftalık aktif, geri gelme ve öğretmen kodu sayıları; "Solfado büyüme
# hedefleri ve aylık durum" panosunun "Gerçekleşen" dosyası bu çıktıdır. Ayda bir çalıştırılır (docs/ACIK-ISLER.md 3).
# Kullanım: python3 scripts/aylik-durum.py onceki.json > aylik-durum.json  (Cloudflare kimliği ortamdan)
# onceki.json: ilk seferde aylik-durum-eski.py'nin son çıktısı, sonra bu betiğin bir önceki çıktısı. Cihaz numaralı eski
# tablolar silindiği için geçmiş ayların rakamları oradan taşınır; geçiş ayında eski ve yeni kurulumlar toplanır.
# Tanımlar (panelle aynı): haftalık aktif = ay içinde biten son tam haftada (Pazartesi–Pazar) açan cihaz; geri gelme =
# ay içinde başlayan haftaların kurulumlarından tam 7. / 30. gün açanlar. Aylık aktif kimliksiz sayımla bilinemez (boş).
import datetime as dt
import json
import pathlib
import subprocess
import sys

DB = "0d689b88-49b1-4c12-bed4-cbe67b5c1616"
ESKI = "Eski sistemin satırları"
gun = dt.date.fromisoformat


def sorgu(sql):
    hesap = json.loads(subprocess.check_output(["curl", "-s", "https://api.cloudflare.com/client/v4/accounts"]))["result"][0]["id"]
    url = f"https://api.cloudflare.com/client/v4/accounts/{hesap}/d1/database/{DB}/query"
    cevap = json.loads(subprocess.check_output(["curl", "-s", "-X", "POST", url, "-H", "content-type: application/json", "-d", json.dumps({"sql": sql})]))
    if not cevap.get("success"):
        sys.exit(f"D1 sorgusu olmadı: {cevap.get('errors')}")
    return cevap["result"][0]["results"]


def eski_satirlar(onceki):
    """Önceki çıktıdan eski sistemin satırları: bu betiğin çıktısında meta'da saklı, eski betiğinkinde satırların kendisi"""
    for m in onceki.get("meta", []):
        if m["label"] == ESKI:
            return json.loads(m["value"])
    return onceki.get("rows", [])


def hesapla(sayimlar, eski, bugun):
    """sayimlar: {day, platform, metric, value, n}; eski: eski sistemin ay satırları"""
    def topla(metric, bas, son, value=None, platform=None):
        return sum(
            s["n"] for s in sayimlar
            if s["metric"] == metric and bas <= gun(s["day"]) <= son
            and (value is None or s["value"] == value) and (platform is None or s["platform"] == platform)
        )

    if not sayimlar:
        return eski
    ilk = min(gun(s["day"]) for s in sayimlar)
    ay_eski = {r["ay"]: r for r in eski}
    satirlar = [r for r in eski if r["ay"] < f"{ilk:%Y-%m}"]
    toplam = satirlar[-1]["toplam_kurulum"] if satirlar else 0
    hafta1 = dt.timedelta(days=7)
    y, m = ilk.year, ilk.month
    while (y, m) <= (bugun.year, bugun.month):
        bas = dt.date(y, m, 1)
        y, m = (y + 1, 1) if m == 12 else (y, m + 1)
        son = min(dt.date(y, m, 1) - dt.timedelta(days=1), bugun)
        onceki = ay_eski.get(f"{bas:%Y-%m}", {})
        yeni = topla("install", bas, son)
        toplam += yeni + onceki.get("yeni_kurulum", 0)
        # Ay içinde bitmiş son tam hafta; yeni sayımların tamamı bu haftayı kapsamıyorsa eski rakam kalır
        pazar = son - dt.timedelta(days=(son.weekday() + 1) % 7)
        if pazar == bugun:
            pazar -= hafta1
        pazartesi = pazar - dt.timedelta(days=6)
        haftalik = topla("active_week", pazartesi, pazar) if pazartesi >= ilk and pazar >= bas else onceki.get("haftalik_aktif")

        def geri(n):
            # Son cihazının n. günü geçmiş kurulum haftaları (ay içinde başlayan)
            kurulan = donen = 0
            h = bas + dt.timedelta(days=-bas.weekday() % 7)
            while h <= son:
                if h + dt.timedelta(days=6 + n) < bugun:
                    kurulan += topla("install", h, h + dt.timedelta(days=6))
                    donen += topla(f"return{n}", h, bugun + dt.timedelta(days=1), value=h.isoformat())
                h += hafta1
            return round(100 * donen / kurulan, 1) if kurulan else onceki.get(f"gun{n}_yuzde")

        satirlar.append({
            "ay": f"{bas:%Y-%m}",
            "yeni_kurulum": yeni + onceki.get("yeni_kurulum", 0),
            "yeni_ios": topla("install", bas, son, platform="ios") + onceki.get("yeni_ios", 0),
            "yeni_android": topla("install", bas, son, platform="android") + onceki.get("yeni_android", 0),
            "toplam_kurulum": toplam,
            "aylik_aktif": None,
            "haftalik_aktif": haftalik,
            "gun7_yuzde": geri(7),
            "gun30_yuzde": geri(30),
            "ogretmen_kodu": topla("first", bas, son, value="teacher_code") + onceki.get("ogretmen_kodu", 0),
            "gun_sayisi": (son - bas).days + 1,
        })
    return satirlar


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Kullanım: python3 scripts/aylik-durum.py onceki.json > aylik-durum.json (önceki aylar bu dosyadan taşınır)")
    eski = eski_satirlar(json.loads(pathlib.Path(sys.argv[1]).read_text()))
    # Günler telefonun günü; bugün Türkiye saatiyle
    bugun = (dt.datetime.now(dt.timezone.utc) + dt.timedelta(hours=3)).date()
    sayimlar = sorgu(
        "SELECT day, platform, metric, value, SUM(n) AS n FROM counts "
        "WHERE metric IN ('install', 'active_week', 'return7', 'return30') OR (metric = 'first' AND value = 'teacher_code') "
        "GROUP BY day, platform, metric, value"
    )
    json.dump({
        "rows": hesapla(sayimlar, eski, bugun),
        "meta": [
            {"label": "aylik-durum.py", "value": pathlib.Path(__file__).read_text(), "type": "code", "lang": "python"},
            {"label": "Girdi", "value": "D1 solvato: counts (install, active_week, return7, return30, first teacher_code)"},
            {"label": ESKI, "value": json.dumps(eski, ensure_ascii=False)},
            {"label": "Hesaplandı", "value": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")},
        ],
    }, sys.stdout, ensure_ascii=False, indent=1)
