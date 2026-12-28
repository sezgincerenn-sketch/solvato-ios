# Native performans ölçümleri

GitHub Actions her `ios-native` gönderiminde iPhone simülatöründe ölçer (SolvatoUITests/PerformanceTests).
En yeni ölçüm en üstte; değer denemelerin ortancası (9 Aralık'tan önce ortalama). 🔴 sınırı aşan değer (iş kırmızı
olur). Sınırlar: docs/ozellikler/erisilebilirlik-ipad.md.
Uygulama boyutu TestFlight koşusunun özetinde; kaydırma takılması ve Ritmi Tut dokunuş gecikmesi cihazda elle ölçülür.

| Tarih | Commit | Soğuk açılış | Sekme geçişi | Bellek (tur, tepe) |
| --- | --- | --- | --- | --- |
| Sınır | | 8 sn | 0,3 sn | 150 MB |
| 2026-12-28 22:47 | 614ac43 | 🔴 11,9 sn | — | 73 MB |
| 2026-12-27 22:44 | 48171f1 | 3,64 sn | — | 72 MB |
| 2026-12-17 20:41 | 2786bd4 | 🔴 20,85 sn | — | — |
| 2026-12-09 23:41 | c4a1036 | 🔴 9,5 sn | — | — |
| 2026-12-07 19:02 | 238507e | 🔴 8,19 sn | — | 73 MB |
| 2026-12-07 15:13 | ed176a6 | 🔴 9,36 sn | — | 74 MB |
| 2026-12-07 00:16 | 8f3715a | 🔴 13,39 sn | — | 72 MB |
| 2026-12-04 01:07 | 612fb44 | 🔴 5,07 sn | — | 73 MB |
| 2026-12-04 00:35 | 1ff48fa | 🔴 4,43 sn | — | — |
| 2026-12-03 23:21 | b6dae6b | 3,75 sn | — | — |
| 2026-12-03 22:17 | 0a3db76 | 🔴 4,27 sn | — | 72 MB |
| 2026-12-03 12:38 | 9dee84d | 🔴 5,3 sn | — | — |
| 2026-12-03 11:11 | a4d0eb3 | 🔴 13,15 sn | — | 72 MB |
| 2026-12-02 21:21 | 0ced00f | 🔴 5,57 sn | — | — |
| 2026-12-02 20:11 | ffc4a5d | 3,6 sn | — | 72 MB |
| 2026-11-30 09:05 | d6cbe46 | 3,25 sn | — | — |
| 2026-11-30 00:52 | d0c7c13 | 🔴 4,7 sn | — | 72 MB |
| 2026-11-29 23:31 | c195a9c | 🔴 4,38 sn | — | 73 MB |
| 2026-11-29 22:36 | b151883 | 3,41 sn | — | 73 MB |
| 2026-11-29 21:33 | caaa819 | 3,62 sn | — | — |
| 2026-11-29 19:55 | a04f2e4 | 🔴 5,37 sn | — | 71 MB |
| 2026-11-29 19:36 | 4bc6b27 | 3,31 sn | — | 72 MB |
| 2026-11-29 19:11 | 2ea6851 | 🔴 4,31 sn | — | 73 MB |
| 2026-11-29 18:39 | 3e6f481 | 2,21 sn | — | 72 MB |
| 2026-11-29 18:04 | 8e1d023 | 3,56 sn | — | 72 MB |
| 2026-11-29 15:53 | 44c94e5 | 🔴 6,6 sn | — | 73 MB |
| 2026-11-29 14:48 | d861e6c | 🔴 4,45 sn | — | 73 MB |
| 2026-11-29 13:43 | 9766c71 | 3,73 sn | — | 72 MB |
| 2026-11-28 19:56 | f43cc59 | 🔴 7,46 sn | — | — |
| 2026-11-28 18:36 | 347d62f | 🔴 4,14 sn | — | 73 MB |
| 2026-11-28 14:08 | 1851a6e | 3,33 sn | — | 71 MB |
| 2026-11-28 00:02 | 87239bf | 🔴 4,23 sn | — | 73 MB |
| 2026-11-27 21:36 | bd2e5b8 | 🔴 4,32 sn | 0,26 sn | — |
| 2026-11-27 19:45 | 97c68c6 | 🔴 4,04 sn | 0,28 sn | 73 MB |
| 2026-11-27 18:00 | 79abb28 | 🔴 4,35 sn | 0,2 sn | 72 MB |
| 2026-11-27 15:30 | 3f82e8e | 🔴 6,61 sn | 0,1 sn | — |
| 2026-11-27 14:55 | 7bfd203 | 🔴 4,48 sn | 0,08 sn | 56 MB |
| 2026-11-27 13:10 | 7bfd203 | 🔴 3,41 sn | 0,07 sn | 55 MB |
