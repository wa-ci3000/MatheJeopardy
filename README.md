# MatheJeopardy

Mathe-Quiz im Jeopardy-Stil für Klasse 10 am Gymnasium Baden-Württemberg.
Eine Flutter-App für **Android** und **iOS**.

- **Kapitel 1** (Ganzrationale Funktionen, 35 Fragen aus dem Original-Spielfeld) ist kostenlos.
- **Kapitel 2–4** (Trigonometrische Funktionen, Binomialverteilung, Einführung in die Differentialrechnung) werden freigeschaltet durch
  - **Kauf** (Nicht-Verbrauchsprodukt) oder
  - **5 vollständig angesehene Werbungen** (Rewarded Ads).
- Ein Kauf „Alle Kapitel“ ist optional vorbereitet.

## Projektstruktur

```
assets/content/          Fragen als JSON (index.json listet die Kapitel)
assets/images/ch01/      Grafiken aus der Original-Präsentation
lib/                     Flutter-Code
  config/app_config.dart Freischalt-Logik, Produkt-IDs, Werbe-IDs
  services/              Freischaltung, Käufe, Werbung
  screens/               Startseite, Spielfeld, Frage
test/                    Inhalts-Tests
tools/validate_content.py  Prüft alle Inhalte (Werte 1–5 je Kategorie, Bilder vorhanden)
scripts/create_platforms.sh  Erzeugt android/ und ios/ (inkl. Xcode-Projekt) und passt sie an
.github/workflows/build.yml  CI: Debug-APK, Release-APK, AAB, iOS-Xcode-Archiv
```

## Spielprinzip

1. Kapitel wählen. Gesperrte Kapitel öffnen das Freischalt-Fenster.
2. Im Spielfeld eine Frage antippen. Die Punkte sind 100 × Stufe (100 bis 500).
3. Frage lesen, dann „Lösung anzeigen“.
4. Das Team, das gerade antwortet, bekommt bei „Richtig“ die Punkte, bei „Falsch“ werden sie abgezogen.
   „Ohne Punkte“ beendet die Frage ohne Änderung.

## Debug- und Release-Builds

Die Freischaltung hängt am Build-Typ:

| Build | Befehl | Inhalt |
|---|---|---|
| **Debug-APK** | `flutter build apk --debug` | Alle Kapitel sind frei (`kDebugMode`) |
| **Release-APK** | `flutter build apk --release` | Nur Kapitel 1 ist frei, der Rest ist gesperrt |
| **AAB** | `flutter build appbundle --release` | Für Google Play, gleiche Freischaltung wie Release-APK |
| **iOS** | `flutter build ipa --release --no-codesign` | Xcode-Archiv, danach in Xcode signieren |

Die Debug-APK liegt unter `build/app/outputs/flutter-apk/app-debug.apk`,
die Release-APK unter `app-release.apk`, das AAB unter `build/app/outputs/bundle/release/app-release.aab`.

## Einrichtung (einmalig, lokal oder auf dem Mac)

Voraussetzung: **Flutter 3.27.x** (in CI fest gepinnt). Für iOS zusätzlich macOS, Xcode und CocoaPods.

```bash
flutter pub get
bash scripts/create_platforms.sh     # erzeugt android/ und ios/ und passt sie an
python3 tools/validate_content.py    # Inhalte prüfen
flutter test
flutter run                          # Debug auf Gerät/Emulator (alle Kapitel frei)
```

Auf dem Mac danach `open ios/Runner.xcworkspace` in Xcode öffnen, Team und Signing setzen.

## Store-Einrichtung (vor dem Veröffentlichen)

### Werbung (Google AdMob)
1. AdMob-Konto anlegen, je Plattform eine App anlegen.
2. Je Plattform eine **Belohnungs-Anzeige** (Rewarded) anlegen.
3. IDs in CI-Secrets hinterlegen bzw. lokal übergeben:
   - `ADMOB_ANDROID_APP_ID`, `ADMOB_IOS_APP_ID` (für `create_platforms.sh`)
   - `ADMOB_REWARDED_ANDROID`, `ADMOB_REWARDED_IOS` (für `--dart-define`)
4. Ohne diese Werte verwendet die App Googles **Test-IDs**. Im Store dürfen keine Test-IDs laufen.

### In-App-Käufe
Diese Produkte als **Nicht-Verbrauchsprodukte** (Non-consumable) anlegen, mit exakt diesen IDs:

| Produkt-ID | Vorschlag Preis |
|---|---|
| `unlock_ch02_trigonometrie` | 1,99 € |
| `unlock_ch03_binomialverteilung` | 1,99 € |
| `unlock_ch04_differentialrechnung` | 1,99 € |
| `unlock_alle_kapitel` | 4,99 € |

### Android: Release-Signing
Das AAB muss mit einem Upload-Key signiert sein, sonst nimmt Google Play es nicht an.

1. Keystore erzeugen: `keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. `android/key.properties` anlegen (wird nicht committet):
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. In `android/app/build.gradle.kts` vor `android { ... }`:
   ```kotlin
   import java.util.Properties

   val keystoreProps = Properties().apply {
       val f = rootProject.file("key.properties")
       if (f.exists()) load(f.inputStream())
   }
   ```
   Und im `android { ... }`-Block:
   ```kotlin
   signingConfigs {
       create("release") {
           keyAlias = keystoreProps["keyAlias"] as String
           keyPassword = keystoreProps["keyPassword"] as String
           storeFile = file(keystoreProps["storeFile"] as String)
           storePassword = keystoreProps["storePassword"] as String
       }
   }
   buildTypes {
       release {
           signingConfig = signingConfigs.getByName("release")
       }
   }
   ```
   Der Keystore muss zusätzlich sicher gesichert werden (Google Play App Signing kann den Schlüssel verwalten).

### iOS
- Apple Developer Program, App-ID `de.mathejeopardy.app` anlegen.
- In App Store Connect die In-App-Produkte oben anlegen.
- Im Xcode-Archiv signieren und hochladen (Organizer oder Transporter).

## Jugendschutz und Datenschutz (wichtig)

Die Zielgruppe ist 15–16 Jahre alt. Das hat rechtliche Folgen:

- **DSGVO:** In Deutschland liegt die Altersgrenze für eine eigene Einwilligung in Datenverarbeitung bei **16 Jahren** (Art. 8 DSGVO). Für jüngere Nutzer braucht es die Zustimmung der Eltern. Ein Einwilligungsdialog (z. B. Googles UMP-SDK) ist deshalb Pflicht, bevor personalisierte Werbung ausgeliefert wird.
- **Werbung für Minderjährige:** Empfehlung: nicht personalisierte Werbung für alle Nutzer, bis das Einwilligungsmanagement steht. Im AdMob-Konto die Einstellungen für Kinder/Minderjährige prüfen.
- **Altersfreigabe:** In Play Console und App Store Connect ehrlich angeben (bei Zielgruppe unter 13 gelten die strengeren Families-Richtlinien).
- **Käufe:** Minderjährige kaufen nur mit Zustimmung der Eltern (Ask to Buy / Familienfreigabe). Das liegt bei Google und Apple, die App muss das nicht selbst lösen.
- **Datenschutzerklärung:** Pflicht im Store. Sie muss Werbung, Käufe und lokal gespeicherte Freischaltungen beschreiben.

## Bekannte Einschränkungen

- **Freischaltung ist lokal:** Der Status wird im Gerät gespeichert (`shared_preferences`). Käufe werden über Google/Apple bestätigt, aber nicht über einen eigenen Server geprüft. Ein manipuliertes Gerät kann die Sperre umgehen. Für ein Lernspiel ist das vertretbar, Server-Prüfung der Käufe wäre die Erweiterung.
- **Inhalte:** Die Fragen sind mit Sorgfalt geprüft, aber vor der Veröffentlichung sollte eine Lehrkraft sie gegenlesen.
- **Mathematik-Darstellung:** Formeln stehen als Unicode-Text (z. B. x², √x). Für komplexere Formeln wäre eine Formelbibliothek wie `flutter_math_fork` sinnvoll.

## Korrekturen gegenüber der Vorlage

In der Präsentation `17__Jeopardy_Abschluss.pptx` waren zwei Lösungen unvollständig:

- Folie 5: `1/x² < 0,01` hat die Lösung **|x| > 10**. Die Vorlage nannte nur x > 10, x < −10 fehlte.
- Folie 6: `1/x² > 10⁶` hat die Lösung **0 < |x| < 1/1000**. Die Vorlage nannte nur die positiven x.

Beide sind in `ch01_ganzrationale_funktionen.json` korrigiert und mit einem Hinweis versehen.

## Inhalte erweitern

Ein neues Kapitel ist eine neue JSON-Datei in `assets/content/` mit `id`, `number`, `title`, `subtitle` und genau 5 Kategorien à 5 Fragen (`value` 1 bis 5). Dann den Dateinamen in `index.json` eintragen und `python3 tools/validate_content.py` ausführen. Für das Produkt im Store eine neue ID `unlock_<id>` anlegen.

Noch nicht enthalten, aber nach gleichem Schema ergänzbar: „Einführung in die analytische Geometrie“ und „Anwendungen der Differentialrechnung“ aus dem Beispielcurriculum Klasse 10 Gymnasium BW.
