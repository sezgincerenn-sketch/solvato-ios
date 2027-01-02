#!/bin/bash
# Gerçek Android ekranlarından hareketli kayıt. Kullanım: kayit.sh <solvato-android yolu> <çıktı klasörü> [kayıt adı…]
# (anasayfa tur ogren ritim duello ilerleme sonuc kod; ad verilmezse hepsi). Android SDK gerekir (sdk.dir).
# Kaydediciyi test klasörüne geçici kopyalar, bitince geri alır; android reposuna bir şey eklenmez.
set -e
BURA=$(cd "$(dirname "$0")" && pwd); AND=$1; CIK=$2; shift 2
H=$AND/app/src/test/kotlin/com/solvato/app/KayitAraci.kt
cp "$BURA/KayitAraci.kt" "$H"; trap 'rm -f "$H"' EXIT
T=(); if [ $# = 0 ]; then T=(--tests '*KayitAraci*'); else for a in "$@"; do T+=(--tests "*KayitAraci.$a"); done; fi
(cd "$AND" && ./gradlew :app:testDebugUnitTest "${T[@]}" --console=plain $GRADLE_EK)
mkdir -p "$CIK"; cp -r "$AND/app/build/kayit/." "$CIK/"
