#!/usr/bin/env bash
# Instagram Reels için ham ekran kayıtları: uygulamayı simülatör için derler, 6,9 inç iPhone simülatöründe
# ReelsTests'teki her testi koşarken ekranı videoya kaydeder (build/reels/<test>.mp4) ve olay anlarını
# (REELS|olay|zaman) build/reels/<test>.txt'e yazar. Kurgu: scripts/reels-kurgu.py (Linux'ta, ffmpeg).
# Mac'te, `xcodegen generate` sonrası depo kökünden çalışır. Kullanan: .github/workflows/reels.yml.
cd "$(dirname "$0")/.."
set -o pipefail
if ! xcrun simctl list runtimes | grep -q "^iOS"; then xcodebuild -downloadPlatform iOS; fi
xcrun simctl list runtimes -j > /tmp/runtimes.json
xcrun simctl list devicetypes -j > /tmp/types.json
python3 scripts/native-simulatorler.py /tmp/runtimes.json /tmp/types.json > /tmp/devices.txt
LINE=$(grep '^magaza|' /tmp/devices.txt | head -1)
[ -n "$LINE" ] || LINE=$(grep '^iphone|' /tmp/devices.txt | head -1)
IFS='|' read -r SLUG TYPE RUNTIME <<< "$LINE"
mkdir -p build/reels
xcodebuild build-for-testing -project ios-native/Solvato.xcodeproj -scheme Solvato \
  -destination "generic/platform=iOS Simulator" -derivedDataPath build/dd \
  CODE_SIGNING_ALLOWED=NO < /dev/null > build/reels/derleme.log 2>&1 || true
grep -q "TEST BUILD SUCCEEDED" build/reels/derleme.log || { grep -E "error:" build/reels/derleme.log | sort -u | head -40; tail -25 build/reels/derleme.log; exit 1; }
UDID=$(xcrun simctl create "solvato-reels" "$TYPE" "$RUNTIME")
echo "Simülatör: $TYPE ($UDID)"
xcrun simctl boot "$UDID" > /dev/null 2>&1 || true
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1 || true
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 \
  --cellularMode active --cellularBars 4 --wifiBars 3 > /dev/null 2>&1 || true
# İlk açılışın yavaşlığı kayda girmesin: bir kez boşa koş (test atlanır ama uygulama yüklenir)
xcodebuild test-without-building -project ios-native/Solvato.xcodeproj -scheme Solvato \
  -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath build/dd \
  -only-testing:SolvatoUITests/ReelsTests < /dev/null > /dev/null 2>&1 || true
TESTLER=${REELS_TESTLER:-"testReelsSolAnahtari testReelsFaAnahtari testReelsRitmiTut"}
for T in $TESTLER; do
  rm -f "build/reels/$T.mp4"
  xcrun simctl io "$UDID" recordVideo --codec=h264 --force "build/reels/$T.mp4" > /dev/null 2>&1 &
  REC=$!
  sleep 2
  python3 -c "import time;print('REELS|kayit|%.3f'%time.time())" > "build/reels/$T.txt"
  TEST_RUNNER_SOLVATO_REELS=1 xcodebuild test-without-building -project ios-native/Solvato.xcodeproj -scheme Solvato \
    -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath build/dd \
    -only-testing:"SolvatoUITests/ReelsTests/$T" -test-timeouts-enabled YES -maximum-test-execution-time-allowance 600 \
    < /dev/null > "build/reels/$T.log" 2>&1 || true
  sleep 1
  kill -INT "$REC"; wait "$REC" 2>/dev/null || true
  grep -oE "REELS\|[a-z0-9]+\|[0-9.]+" "build/reels/$T.log" | grep -v "|kayit|" >> "build/reels/$T.txt" || true
  echo "── $T ──"; cat "build/reels/$T.txt"
  grep -E "error:|failed \(|XCTAssert|skipped" "build/reels/$T.log" | sort -u | head -20 || true
  ls -lh "build/reels/$T.mp4" || true
done
ls build/reels/*.mp4 > /dev/null 2>&1 || { echo "Video yok"; exit 1; }
