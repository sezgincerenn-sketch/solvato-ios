# Hesap sunucusu sözleşmesi (solvato-admin)

> **Eski sürümlerin sözleşmesi (26 Aralık 2026).** Yeni sürüm yalnız geçiş için `GET /sync` ve `DELETE /account/moved`
> kullanır (60 gün); giriş, `POST /account` ve `PUT /sync` yeni sunucuda 503 döner. Güncel düzen
> `veri-kullanici-hesabinda.md`, yollar `solvato-admin` `README.md`.

Uygulama tarafı yazıldı (29 Kasım 2026, `docs/ozellikler/hesap.md`); sunucu bu sözleşmeye göre `solvato-admin`
reposunda yazılacak (Cloudflare Worker + D1). Uygulamadaki karşılıkları: `SolvatoCore/App/Account.swift`
(`AccountAPI`, istek gövdeleri ve yanıtların okunması), `SolvatoCore/Logic/Sync.swift` (belge ve birleştirme),
`Solvato/Account/AccountNetwork.swift` (HTTPS istemcisi).

## Genel

- Adres `https://<ad>.<hesap>.workers.dev` (uygulamada `AccountConfig.serverBase`). Yalnız HTTPS, gövdeler JSON.
- Oturum: girişte sunucunun verdiği rastgele, uzun anahtar (`session`); uygulama Keychain'de tutar ve
  `Authorization: Bearer <session>` ile gönderir. Sunucu yalnız özetini (SHA-256) saklar.
- Hata kodları: `401` oturum geçersiz (uygulama Misafir olur, telefondaki ilerleme kalır), `409` eşitleme çakışması,
  `5xx` ve ağ hatası uygulamada "Çevrimdışı". İstek sınırı: kimlik başına ve IP başına (ör. dakikada 30); aşılırsa `429`.
- Saklanan: sağlayıcı (`apple` / `google`), sağlayıcının kullanıcı kimliği (`sub`), Apple için yenileme anahtarı
  (şifreli; hesap silinince iptal için), ilerleme belgesi ve sürümü, oturum özetleri. **Saklanmayan:** e-posta, ad,
  doğum yılı, cihaz bilgisi, IP (günlüklerde de tutulmaz).

## Giriş

### `POST /auth/apple`

```json
{ "identityToken": "…", "authorizationCode": "…", "nonce": "…" }
```

Sunucu kimlik belgesini Apple'ın anahtarlarıyla doğrular (imza, `iss` = `https://appleid.apple.com`, `aud` =
`com.solvato.app`, süre, `nonce` = SHA-256(gelen nonce)). Kimlik `sub`.

### `POST /auth/google`

```json
{ "code": "…", "codeVerifier": "…", "redirectUri": "com.googleusercontent.apps.…:/oauth2redirect" }
```

Sunucu kodu Google'da (`oauth2.googleapis.com/token`, iOS istemci kimliği, PKCE; istemci sırrı yok) kimlik belgesiyle
değiştirir, belgeyi doğrular (`aud` = iOS istemci kimliği). Kapsam `openid profile` (Revize 1); e-posta istenmez.
Kimlik belgesindeki ilk ad (`given_name`) yalnız yeni kimliğin yanıtında (`ticket` ile birlikte `name`) uygulamaya
iletilir; sunucu onu **saklamaz, bilete koymaz ve günlüğe yazmaz**. Var olan hesabın yanıtında ad yok.

### Yanıt (ikisi için de)

- Bu kimlikle hesap **varsa**: `200 {"session": "…"}`.
- **Yoksa**: `200 {"ticket": "…"}` (Google'da ad varsa `{"ticket": "…", "name": "Ada"}`) — hiçbir şey saklanmaz. Bilet sunucunun imzaladığı, 10 dakika geçerli bir belge:
  sağlayıcı, `sub` ve (Apple'da) yenileme anahtarı şifreli olarak içinde. Uygulama bu arada yaş sorar; 13 yaşından
  küçükse bileti atar ve sunucuya başka istek göndermez.

### `POST /account`

```json
{ "ticket": "…" }
```

Bileti doğrular, hesabı açar: `201 {"session": "…"}`. Aynı kimlikle hesap bu arada açıldıysa var olan hesabın oturumu
döner.

## Hesabı silme: `DELETE /account`

Oturumlu. Kullanıcının bütün kayıtları (kimlik, belge, oturumlar) silinir; Apple hesabında Apple'ın
`appleid.apple.com/auth/revoke` isteğiyle bağlantı kaldırılır. `204`. Aynı kimlikle sonraki giriş `ticket` döner (temiz
hesap).

Apple'ın sunucudan sunucuya bildirimleri (`consent-revoked`, `account-delete`): o kimliğin oturumları silinir (uygulama
sonraki istekte `401` alır). Uygulama ayrıca açılışta Apple'a kimlik durumunu sorar.

## Eşitleme

### `GET /sync`

`200 {"version": 7, "doc": {…}}`; hesap yeni açıldıysa `{"version": 0, "doc": null}`.

### `PUT /sync`

```json
{ "version": 7, "doc": { … } }
```

`version` sunucudakiyle aynıysa belge yazılır, sürüm bir artar: `200 {"version": 8}`. Değilse yazılmaz:
`409 {"version": 9, "doc": {…}}` (güncel belge); uygulama birleştirip yeniden gönderir.

Sunucu belgenin içini **yorumlamaz** ve birleştirmez (kurallar uygulamada, `Sync.merge`, testli); yalnız saklar.
Sınır: belge en çok 512 KB.

### Belge biçimi (`format: 1`)

```json
{
  "format": 1,
  "epoch": 0,
  "devices": { "<cihaz kimliği>": {/* notausta_stats_v1 biçiminde, o cihazın eklediği */} },
  "settings": { "name": { "v": "Ada", "t": 1795000000000 }, "dailyGoal": { "v": 20, "t": 1795000000000 } },
  "theme": { "v": "dark", "t": 1795000000000 },
  "daily": { "2026-11-29": { "date": "2026-11-29", "correct": 8, "sec": 41, "marks": "🟩🟥…" } }
}
```

- `devices`: her cihaz yalnız kendi payını yazar; hesaptaki toplam payların birleşimi (tur bir kez sayılır).
- `epoch`: İlerlemeyi sıfırla her seferinde artırır; eski dönemin payları silinir.
- `settings` / `theme`: alan alan değer ve son değiştirilme anı (ms); en son değiştirilen kazanır.
- `daily`: her gün için ilk kaydedilen.

## Tablolar (D1, öneri)

| Tablo        | Alanlar                                                                      |
| ------------ | ---------------------------------------------------------------------------- |
| `users`      | `id`, `created_at`                                                           |
| `identities` | `provider`, `sub` (birlikte benzersiz), `user_id`, `apple_refresh` (şifreli) |
| `sessions`   | `token_hash`, `user_id`, `created_at`, `last_used_at`                        |
| `docs`       | `user_id`, `version`, `body` (JSON), `updated_at`                            |
