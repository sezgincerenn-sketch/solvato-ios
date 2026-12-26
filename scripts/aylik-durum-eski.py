# ESKİ kullanım tablolarından (cihaz numaralı; `an_devices`, `an_days`, `an_events`) aylık durum. Yeni sürüm yayınlanıp sunucu
# değişince, eski tablolar silinmeden hemen önce SON KEZ çalıştırılır; çıktısı `aylik-durum.py`'ye verilir (docs/ACIK-ISLER.md 3,
# solvato-admin README "Yayın sırası"). Tablolar silinince bu dosya da silinir. Kullanım:
# python3 scripts/aylik-durum-eski.py > eski.json
#
# Aylık durum: sunucudaki kullanım verisinden (D1 "solvato") her ay için kurulum, aktif cihaz, geri gelme ve öğretmen
# kodu sayılarını çıkarır; "Solfado büyüme hedefleri ve aylık durum" panelinin "Gerçekleşen" dosyası bu çıktıdır.
# Cloudflare kimliği ortamdan.
import datetime as dt
import json
import pathlib
import subprocess
import sys

DB = "0d689b88-49b1-4c12-bed4-cbe67b5c1616"
ILK_AY = "2026-12"


def sorgu(sql):
    hesap = json.loads(subprocess.check_output(["curl", "-s", "https://api.cloudflare.com/client/v4/accounts"]))["result"][0]["id"]
    url = f"https://api.cloudflare.com/client/v4/accounts/{hesap}/d1/database/{DB}/query"
    cevap = json.loads(subprocess.check_output(["curl", "-s", "-X", "POST", url, "-H", "content-type: application/json", "-d", json.dumps({"sql": sql})]))
    return cevap["result"][0]["results"]


gun = dt.date.fromisoformat
bugun = (dt.datetime.now(dt.timezone.utc) + dt.timedelta(hours=3)).date()  # Türkiye saati, sunucudaki gün de böyle
cihazlar = sorgu("SELECT id, first_day, platform FROM an_devices")
gunler = sorgu("SELECT device, day FROM an_days")
kod = sorgu("SELECT device, day FROM an_events WHERE name = 'teacher_code' AND json_extract(props, '$.action') = 'applied'")

acik = {}
for g in gunler:
    acik.setdefault(g["device"], set()).add(gun(g["day"]))
gune_gore = {}
for g in gunler:
    gune_gore.setdefault(gun(g["day"]), set()).add(g["device"])


def aylar():
    y, m = map(int, ILK_AY.split("-"))
    while (y, m) <= (bugun.year, bugun.month):
        yield y, m
        y, m = (y + 1, 1) if m == 12 else (y, m + 1)


satirlar = []
toplam = 0
for y, m in aylar():
    bas = dt.date(y, m, 1)
    son = min((dt.date(y + 1, 1, 1) if m == 12 else dt.date(y, m + 1, 1)) - dt.timedelta(days=1), bugun)
    ay = f"{y}-{m:02d}"
    yeni = [c for c in cihazlar if bas <= gun(c["first_day"]) <= son]
    toplam += len(yeni)
    aktif = {g["device"] for g in gunler if bas <= gun(g["day"]) <= son}
    # Haftalık aktif: ayın son gününde (ay sürüyorsa bugün) son 7 günde uygulamayı açan cihaz
    hafta = set()
    for k in range(7):
        hafta |= gune_gore.get(son - dt.timedelta(days=k), set())

    def geri(n):
        # Bu ay kurulup n. günü gelmiş cihazlardan n. gün açanların oranı (panelin "Geri gelme" tablosuyla aynı tanım)
        olgun = [c for c in yeni if gun(c["first_day"]) + dt.timedelta(days=n) <= bugun]
        if not olgun:
            return None
        donen = sum(1 for c in olgun if gun(c["first_day"]) + dt.timedelta(days=n) in acik.get(c["id"], set()))
        return round(100 * donen / len(olgun), 1)

    satirlar.append({
        "ay": ay,
        "yeni_kurulum": len(yeni),
        "yeni_ios": sum(1 for c in yeni if c["platform"] == "ios"),
        "yeni_android": sum(1 for c in yeni if c["platform"] == "android"),
        "toplam_kurulum": toplam,
        "aylik_aktif": len(aktif),
        "haftalik_aktif": len(hafta),
        "gun7_yuzde": geri(7),
        "gun30_yuzde": geri(30),
        "ogretmen_kodu": len({k["device"] for k in kod if bas <= gun(k["day"]) <= son}),
        "gun_sayisi": (son - bas).days + 1,
    })

kaynak = pathlib.Path(__file__).read_text()
json.dump({
    "rows": satirlar,
    "meta": [
        {"label": "aylik-durum-eski.py", "value": kaynak, "type": "code", "lang": "python"},
        {"label": "Girdi", "value": "D1 solvato: an_devices, an_days, an_events (teacher_code)"},
        {"label": "Hesaplandı", "value": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")},
    ],
}, sys.stdout, ensure_ascii=False, indent=1)
