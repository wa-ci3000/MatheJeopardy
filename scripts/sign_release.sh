#!/usr/bin/env bash
# Signiert einen unsignierten Release-Build lokal mit deinem Upload-Keystore.
#
#   AAB:  bash scripts/sign_release.sh build/app/outputs/bundle/release/app-release.aab
#   APK:  bash scripts/sign_release.sh build/app/outputs/flutter-apk/app-release-unsigned.apk
#
# Benötigt: jarsigner (JDK) für AAB; zipalign und apksigner (Android-Build-Tools) für APK.
# Optional: KEYSTORE (Standard: android/app/upload-keystore.jks), KEY_ALIAS (Standard: upload)
# Passwörter werden interaktiv abgefragt und nicht gespeichert.
set -euo pipefail

INPUT="${1:?Pfad zur unsignierten Datei angeben}"
KEYSTORE="${KEYSTORE:-android/app/upload-keystore.jks}"
KEY_ALIAS="${KEY_ALIAS:-upload}"

[ -f "$KEYSTORE" ] || { echo "Keystore nicht gefunden: $KEYSTORE"; exit 1; }
[ -f "$INPUT" ] || { echo "Datei nicht gefunden: $INPUT"; exit 1; }

case "$INPUT" in
  *.aab)
    OUT="${INPUT%.aab}-signed.aab"
    cp "$INPUT" "$OUT"
    jarsigner -keystore "$KEYSTORE" -sigalg SHA256withRSA -digestalg SHA-256 "$OUT" "$KEY_ALIAS"
    jarsigner -verify "$OUT" | tail -n 1
    echo "Signiert: $OUT"
    ;;
  *.apk)
    ALIGNED="${INPUT%.apk}-aligned.apk"
    OUT="${INPUT%.apk}-signed.apk"
    zipalign -p -f 4 "$INPUT" "$ALIGNED"
    apksigner sign --ks "$KEYSTORE" --ks-key-alias "$KEY_ALIAS" --out "$OUT" "$ALIGNED"
    rm -f "$ALIGNED"
    apksigner verify --print-certs "$OUT" | head -n 3
    echo "Signiert: $OUT"
    ;;
  *)
    echo "Unbekannter Dateityp (erwartet .aab oder .apk)"
    exit 1
    ;;
esac
