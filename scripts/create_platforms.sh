#!/usr/bin/env bash
# Erzeugt die nativen Projekte android/ und ios/ (inkl. Xcode-Projekt) und passt sie an
# MatheJeopardy an. Einmal ausführen, danach liegen die Projekte im Repo.
#
# Voraussetzung: Flutter-SDK 3.27.x im PATH.
# Optional (für Store-Builds): AdMob-App-IDs
#   ADMOB_ANDROID_APP_ID="ca-app-pub-XXXX~YYYY"
#   ADMOB_IOS_APP_ID="ca-app-pub-XXXX~ZZZZ"
set -euo pipefail

cd "$(dirname "$0")/.."

ORG="de.mathejeopardy"
APP_ID="de.mathejeopardy.app"
ADMOB_ANDROID_APP_ID="${ADMOB_ANDROID_APP_ID:-ca-app-pub-3940256099942544~3347511713}"
ADMOB_IOS_APP_ID="${ADMOB_IOS_APP_ID:-ca-app-pub-3940256099942544~1458002511}"
export ADMOB_ANDROID_APP_ID ADMOB_IOS_APP_ID APP_ID

if [ ! -d android ] || [ ! -d ios ]; then
  echo "==> Erzeuge Plattformprojekte mit flutter create ..."
  TMP="$(mktemp -d)"
  flutter create --platforms=android,ios --org "$ORG" --project-name mathe_jeopardy "$TMP/scaffold" >/dev/null
  [ -d android ] || cp -R "$TMP/scaffold/android" ./android
  [ -d ios ] || cp -R "$TMP/scaffold/ios" ./ios
  rm -rf "$TMP"
else
  echo "==> android/ und ios/ sind vorhanden, flutter create wird übersprungen."
fi

echo "==> Android anpassen ..."
MANIFEST=android/app/src/main/AndroidManifest.xml
# Internet-Berechtigung auch im Release-Build (Werbung und Käufe brauchen sie)
grep -q 'android.permission.INTERNET' "$MANIFEST" || \
  perl -0pi -e 's|(<manifest[^>]*>)|$1\n    <uses-permission android:name="android.permission.INTERNET" />|' "$MANIFEST"
# AdMob-App-ID
grep -q 'com.google.android.gms.ads.APPLICATION_ID' "$MANIFEST" || \
  perl -0pi -e 's|(<application[^>]*>)|$1\n        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="$ENV{ADMOB_ANDROID_APP_ID}" />|' "$MANIFEST"
perl -pi -e 's|android:label="[^"]*"|android:label="MatheJeopardy"|' "$MANIFEST"
# google_mobile_ads braucht mindestens API 23
perl -pi -e 's/flutter\.minSdkVersion/23/g' android/app/build.gradle*
# Android Gradle Plugin und Gradle-Wrapper anheben. Das Flutter-Template nutzt AGP 8.1.0,
# AndroidX-Bibliotheken (z. B. webkit 1.14) verlangen mindestens 8.1.1. AGP 8.9.1 kann API 36.
AGP_VERSION="8.9.1"
GRADLE_VERSION="8.11.1"
export AGP_VERSION GRADLE_VERSION
perl -pi -e 's/(id\s*\(?\s*["\x27]com\.android\.application["\x27]\s*\)?\s*version\s*)["\x27][0-9.]+["\x27]/$1"$ENV{AGP_VERSION}"/' android/settings.gradle*
perl -pi -e 's/com\.android\.tools\.build:gradle:[0-9.]+/com.android.tools.build:gradle:$ENV{AGP_VERSION}/' android/build.gradle*
perl -pi -e 's{gradle-[0-9.]+-(all|bin)\.zip}{gradle-$ENV{GRADLE_VERSION}-all.zip}' android/gradle/wrapper/gradle-wrapper.properties
# Kotlin-Plugin anheben. Aktuelle AndroidX-Bibliotheken sind mit Kotlin 2.x kompiliert,
# das Template-Plugin 1.8.22 bricht mit "was compiled with an incompatible version of Kotlin".
KOTLIN_VERSION="2.1.0"
export KOTLIN_VERSION
perl -pi -e 's/(org\.jetbrains\.kotlin\.android["\x27]?\s*\)?\s*version\s*)["\x27][0-9.]+["\x27]/$1"$ENV{KOTLIN_VERSION}"/' android/settings.gradle*
perl -pi -e 's/(ext\.kotlin_version\s*=\s*)["\x27][0-9.]+["\x27]/$1"$ENV{KOTLIN_VERSION}"/' android/build.gradle*
perl -pi -e 's/(kotlin-gradle-plugin:)[0-9.]+/${1}$ENV{KOTLIN_VERSION}/' android/build.gradle*
# Target-SDK: Google Play verlangt für Updates die jeweils aktuelle API-Stufe.
# Stand Dezember 2026: 36. Bitte in der Play Console die aktuelle Anforderung prüfen.
TARGET_SDK="${TARGET_SDK:-36}"
export TARGET_SDK
perl -pi -e 's/targetSdk = flutter\.targetSdkVersion/targetSdk = $ENV{TARGET_SDK}/; s/targetSdkVersion flutter\.targetSdkVersion/targetSdkVersion $ENV{TARGET_SDK}/' android/app/build.gradle*
perl -pi -e 's/compileSdk = flutter\.compileSdkVersion/compileSdk = $ENV{TARGET_SDK}/; s/compileSdkVersion flutter\.compileSdkVersion/compileSdkVersion $ENV{TARGET_SDK}/' android/app/build.gradle*
# Release bewusst unsigniert lassen. Signiert wird lokal mit scripts/sign_release.sh.
perl -pi -e 's{signingConfig = signingConfigs\.getByName\("debug"\)}{// bewusst unsigniert: Signatur mit scripts/sign_release.sh}; s{signingConfig signingConfigs\.debug}{// bewusst unsigniert: Signatur mit scripts/sign_release.sh}' android/app/build.gradle*
# Application-ID
perl -pi -e 's/com\.example\.mathe_jeopardy/$ENV{APP_ID}/g' android/app/build.gradle*

if [ "$(uname)" = "Darwin" ]; then
  echo "==> iOS anpassen ..."
  PLIST=ios/Runner/Info.plist
  PB=/usr/libexec/PlistBuddy
  set_plist() { # Schlüssel Typ Wert
    $PB -c "Delete :$1" "$PLIST" >/dev/null 2>&1 || true
    $PB -c "Add :$1 $2 $3" "$PLIST"
  }
  set_plist GADApplicationIdentifier string "$ADMOB_IOS_APP_ID"
  set_plist CFBundleDisplayName string "MatheJeopardy"
  # SKAdNetwork-Kennung von Google. Die vollständige Liste steht in der AdMob-Dokumentation.
  $PB -c "Delete :SKAdNetworkItems" "$PLIST" >/dev/null 2>&1 || true
  $PB -c "Add :SKAdNetworkItems array" \
      -c "Add :SKAdNetworkItems:0 dict" \
      -c "Add :SKAdNetworkItems:0:SKAdNetworkIdentifier string cstr6suwn9.skadnetwork" "$PLIST"
  # Mindest-iOS-Version für google_mobile_ads
  perl -pi -e "s/# platform :ios, '[0-9.]+'/platform :ios, '13.0'/" ios/Podfile
  perl -pi -e 's/IPHONEOS_DEPLOYMENT_TARGET = [0-9.]+;/IPHONEOS_DEPLOYMENT_TARGET = 13.0;/g' ios/Runner.xcodeproj/project.pbxproj
  # Bundle-ID (RunnerTests zuerst, sonst greift die allgemeine Regel)
  perl -pi -e 's/PRODUCT_BUNDLE_IDENTIFIER = com\.example\.[^;]*RunnerTests;/PRODUCT_BUNDLE_IDENTIFIER = $ENV{APP_ID}.RunnerTests;/g; s/PRODUCT_BUNDLE_IDENTIFIER = com\.example\.[^;]*;/PRODUCT_BUNDLE_IDENTIFIER = $ENV{APP_ID};/g' ios/Runner.xcodeproj/project.pbxproj
  (cd ios && pod --version >/dev/null 2>&1 && pod install --repo-update >/dev/null) || echo "Hinweis: pod install später in ios/ ausführen."
  echo "==> Fertig. Xcode-Projekt öffnen: open ios/Runner.xcworkspace"
else
  echo "==> iOS-Anpassungen werden nur auf macOS ausgeführt (PlistBuddy, pod). Auf dem Mac erneut starten."
fi

echo "==> Release-Builds sind unsigniert. Signieren: bash scripts/sign_release.sh <Datei>"
