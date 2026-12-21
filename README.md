# MatheJeopardy

Mathe-Quiz im Jeopardy-Stil für Klasse 5 bis 10 am Gymnasium Baden-Württemberg.
Eine Flutter-App für **Android** und **iOS**, Zielgruppe **16+**, Inhalte für die Klassen 5 bis 10.

- **Kapitel 1** (Ganzrationale Funktionen, 35 Fragen aus dem Original-Spielfeld) ist kostenlos.
- **Kapitel 2 bis 9** (Klasse 10: Trigonometrie, Binomialverteilung, Differentialrechnung; Klassen 5 bis 9: Brüche, Prozente, Potenzen, Pythagoras, quadratische Funktionen u. a.) werden freigeschaltet durch
  - **Kauf** (Nicht-Verbrauchsprodukt) oder
  - **5 vollständig angesehene Werbungen**.
- Insgesamt 9 Kapitel mit 235 Fragen für die Klassen 5 bis 10. Ein Kauf „Alle Kapitel“ ist vorbereitet.
- **Werbung ist nicht personalisiert.** Es gibt keine Konten, keine Analyse-Dienste und keine Tracking-Erlaubnis.

## Projektstruktur

```
assets/content/            Fragen als JSON (index.json listet die Kapitel)
assets/images/ch01/        Grafiken aus der Original-Präsentation
assets/legal/              Datenschutzerklärung und Impressum (Quelle für App und Webseite)
lib/                       Flutter-Code
  config/app_config.dart     Freischaltung, Produkt-IDs, Werbe-IDs
  services/                  Freischaltung, Käufe, Werbung, Einwilligung
  screens/                   Startseite, Spielfeld, Frage, Rechtstexte
docs/                      Webseite für Datenschutz und Impressum (GitHub Pages)
store/STORE_ANTWORTEN.md   Antworten für Play Console und App Store Connect
scripts/create_platforms.sh  Erzeugt android/ und ios/ (inkl. Xcode-Projekt) und passt sie an
scripts/sign_release.sh      Signiert unsignierte AAB/APK lokal mit deinem Upload-Keystore
tools/validate_content.py    Prüft alle Inhalte
tools/build_legal_html.py    Erzeugt docs/*.html aus assets/legal/*.md
.github/workflows/build.yml  CI bei jedem Push: Debug-APK, Release-APK, AAB, iOS-Archiv (Artefakte)
.github/workflows/release-aab.yml  Tag v* → unsignierte AAB als GitHub Release
.github/workflows/release-debug-apk.yml  Tag debug-v* → Debug-APK (alles frei) als Pre-Release
```

## Spielmodi

Beim Start wählt man den Modus, über das Menü der Startseite lässt er sich wechseln.

- **Live-Modus:** Der Spielemaster zeigt die Fragen, die Teams antworten vor Ort. Der Spielemaster deckt die Lösung auf und bewertet mit „Richtig“, „Falsch“ oder „Ohne Punkte“.
- **Eingabe-Modus:** Das Team tippt die Antwort ein. Das Spiel prüft automatisch. Richtig gibt die Punkte, falsch gibt 0 Punkte.

Für den Eingabe-Modus hat jede Frage eine Prüfregel (`input` in `assets/content/*.json`):

| Typ | Bedeutung | Beispiel |
|---|---|---|
| `number` | eine Zahl, mit Toleranz | `{"type": "number", "values": [1.5]}` |
| `set` | mehrere Zahlen, Reihenfolge egal, mit `;` getrennt | `{"type": "set", "values": [3, -3]}` |
| `text` | Text, mehrere Varianten möglich, Groß/Klein und Leerzeichen egal | `{"type": "text", "accept": ["x^2+3"]}` |

Zahleingaben akzeptieren Brüche (`3/2`), Dezimalzahlen mit Komma (`1,5`), `π`, `√` und Einheiten (`28 cm²`). Eine Frage kann mit `"question"` in der Prüfregel eine eigene Formulierung für den Eingabe-Modus bekommen.

Die Prüflogik steht in `lib/game/answer_checker.dart` und ist in `test/answer_checker_test.dart` abgedeckt.

## Builds

| Build | Befehl | Inhalt | Signatur |
|---|---|---|---|
| **Debug-APK** | `flutter build apk --debug` | Alle Kapitel frei | Debug-Schlüssel, direkt installierbar |
| **Release-APK** | `flutter build apk --release` | Nur Kapitel 1 frei | **unsigniert**, mit `scripts/sign_release.sh` signieren |
| **AAB** | `flutter build appbundle --release` | Nur Kapitel 1 frei | **unsigniert**, mit `scripts/sign_release.sh` signieren |
| **iOS** | `flutter build ipa --release --no-codesign` | Xcode-Archiv | in Xcode signieren und hochladen |

Die unsignierten Dateien landen unter:
- `build/app/outputs/bundle/release/app-release.aab`
- `build/app/outputs/flutter-apk/app-release-unsigned.apk`

Die CI-Läufe (GitHub Actions, Tab „Actions“) laden diese Dateien als Artefakte herunter, Name `android-release-unsigned`.

## Einrichtung

Voraussetzung: **Flutter 3.27.x** (in CI fest gepinnt), Java 17. Für iOS zusätzlich macOS, Xcode und CocoaPods.

```bash
flutter pub get
bash scripts/create_platforms.sh     # erzeugt android/ und ios/ und passt sie an
python3 tools/validate_content.py    # Inhalte prüfen
python3 tools/build_legal_html.py    # docs/ aus assets/legal/ erzeugen
flutter test
flutter run                          # Debug auf Gerät/Emulator (alle Kapitel frei)
```

Auf dem Mac danach `open ios/Runner.xcworkspace` in Xcode öffnen, Team und Signierung setzen.

`create_platforms.sh` setzt außerdem: Internet-Berechtigung, AdMob-App-ID, minSdk 23, Target-SDK 36 (`TARGET_SDK` überschreibbar), iOS-Mindestversion 13.0, Bundle-ID `de.mathejeopardy.app` und den Release-Build ohne Debug-Signatur.

Prüfe in der Play Console die aktuell verlangte Target-API. Wenn der Build mit API 36 scheitert, muss Flutter auf eine neuere Version angehoben und der CI-Pin angepasst werden.

## Release erstellen (AAB auf GitHub)

Der Workflow `.github/workflows/release-aab.yml` baut den AAB und veröffentlicht ihn als GitHub Release.

1. In `pubspec.yaml` die Version anpassen, z. B. `version: 1.1.0+2`. Der Teil vor dem `+` muss zum Tag passen, die Zahl nach dem `+` (versionCode) muss bei jedem Upload größer sein.
2. Tag setzen und pushen:
   ```bash
   git tag v1.1.0
   git push origin v1.1.0
   ```
   Oder manuell: GitHub → Actions → „Release AAB“ → „Run workflow“ und den Tag eintragen.
3. Der Workflow prüft Tag und `pubspec.yaml`, baut die AAB und lädt `MatheJeopardy-v1.1.0-unsigned.aab` samt SHA-256-Datei ins Release.
4. Tags mit Bindestrich (z. B. `v1.1.0-beta.1`) werden als Vorabversion markiert.
5. Die AAB herunterladen, mit `scripts/sign_release.sh` signieren und in der Play Console hochladen.

Ein bereits existierendes Release wird aktualisiert: die Dateien werden ersetzt.

Voraussetzungen: Secret `ADMOB_ANDROID_APP_ID` (optional, sonst Test-ID) und `ADMOB_REWARDED_ANDROID` (optional, sonst Test-ID). Die Berechtigung `contents: write` ist im Workflow gesetzt, weitere Zugangsdaten braucht es nicht.

## Debug-APK als Pre-Release (alle Kapitel frei)

Der Workflow `.github/workflows/release-debug-apk.yml` baut eine Debug-APK, in der alle Kapitel freigeschaltet sind, und veröffentlicht sie als Pre-Release.

- Tag im Format `debug-v1.1.0` pushen oder den Workflow manuell starten („Release Debug-APK“).
- Die Version in `pubspec.yaml` muss zum Tag passen.
- Der Tag beginnt mit `debug-`, damit der AAB-Workflow (`v*`) nicht mitläuft.

## Lokal signieren

Den Upload-Keystore erzeugst du selbst, er wird nie ins Repo committet (`.gitignore`):

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

bash scripts/sign_release.sh build/app/outputs/bundle/release/app-release.aab        # → app-release-signed.aab
bash scripts/sign_release.sh build/app/outputs/flutter-apk/app-release-unsigned.apk  # → app-release-unsigned-signed.apk
```

Das Skript fragt die Passwörter interaktiv ab. Für APKs braucht es `zipalign` und `apksigner` aus den Android-Build-Tools (im PATH). Die signierte AAB lädst du in der Play Console hoch.

Google Play App Signing: Beim ersten Upload den Upload-Key registrieren. Den Keystore sicher sichern, ein Verlust kostet viel Zeit.

## Store-Einrichtung

Die Texte und Antworten für beide Konsolen stehen in `store/STORE_ANTWORTEN.md`. Dort sind auch Datensicherheit (Play), App-Datenschutz (Apple), Produkte und Beschreibungen.

### Werbung (Google AdMob)
1. AdMob-Konto anlegen, je Plattform eine App anlegen.
2. Je Plattform eine **Belohnungs-Anzeige** (Rewarded) anlegen.
3. IDs als CI-Secrets hinterlegen bzw. lokal übergeben:
   - `ADMOB_ANDROID_APP_ID`, `ADMOB_IOS_APP_ID` (für `create_platforms.sh`)
   - `ADMOB_REWARDED_ANDROID`, `ADMOB_REWARDED_IOS` (für `--dart-define`)
4. Ohne diese Werte läuft Googles **Test-ID**. Im Store darf keine Test-ID laufen.
5. In AdMob unter Datenschutz/Einwilligung das Formular für EWR, UK und Schweiz einrichten, passend zur Einwilligungsabfrage in der App.

Die App fordert jede Werbung als **nicht personalisiert** an (`AdRequest(nonPersonalizedAds: true)`) und setzt die maximale Inhaltsfreigabe auf PG.

### In-App-Käufe
Als **Nicht-Verbrauchsprodukte** mit exakt diesen IDs anlegen:

| Produkt-ID | Vorschlag Preis |
|---|---|
| `unlock_ch02_trigonometrie` | 1,99 € |
| `unlock_ch03_binomialverteilung` | 1,99 € |
| `unlock_ch04_differentialrechnung` | 1,99 € |
| `unlock_ch05_natuerliche_zahlen` | 1,99 € |
| `unlock_ch06_brueche_dezimalzahlen` | 1,99 € |
| `unlock_ch07_prozent_gleichungen` | 1,99 € |
| `unlock_ch08_potenzen_pythagoras` | 1,99 € |
| `unlock_ch09_quadratisch_aehnlich` | 1,99 € |
| `unlock_alle_kapitel` | 9,99 € |

### Datenschutz-Webseite
GitHub → Repo → Settings → Pages → Source: „Deploy from a branch“, Branch `main`, Ordner `/docs`.
Die Seiten sind danach unter https://wa-ci3000.github.io/MatheJeopardy/datenschutz.html und `/impressum.html` erreichbar.

Vor der Veröffentlichung in `assets/legal/datenschutz.md` und `impressum.md` alle Platzhalter in eckigen Klammern ausfüllen (Name, Anschrift, E-Mail, Datum). Danach `python3 tools/build_legal_html.py` ausführen und die Änderungen committen.

## Zielgruppe 16+

- Die Store-Zielgruppe ist 16–17 und 18+. Kinder unter 13 sind ausgeschlossen.
- Werbung ist nicht personalisiert. Es gibt keine Konten und keine Analyse-Dienste.
- Ein Einwilligungsformular (Google UMP) erscheint nur dort, wo es vorgeschrieben ist. Über das Menü „Werbe-Einstellungen“ lässt es sich jederzeit erneut öffnen.
- Die Datenschutzerklärung beschreibt die Datenverarbeitung vollständig. Sie muss vor dem Absenden ausgefüllt werden.

## Bekannte Einschränkungen

- **Freischaltung ist lokal:** Der Status liegt im Gerät (`shared_preferences`). Käufe werden über Google bzw. Apple bestätigt, aber nicht über einen eigenen Server geprüft. Ein manipuliertes Gerät kann die Sperre umgehen.
- **Inhalte:** Die Fragen sind mit Sorgfalt geprüft. Eine Lehrkraft sollte sie vor der Veröffentlichung gegenlesen.
- **Formeln:** Sie stehen als Unicode-Text (z. B. x², √x). Für komplexere Formeln wäre eine Formelbibliothek sinnvoll.
- **Ungeprüfte Plugin-APIs:** Die Flutter-Pakete `google_mobile_ads` (v5), `in_app_purchase` (v3) und die UMP-Aufrufe wurden nicht gegen einen echten Build geprüft. Die erste CI-Runde zeigt, ob Anpassungen nötig sind.

## Korrekturen gegenüber der Vorlage

In der Präsentation `17__Jeopardy_Abschluss.pptx` waren zwei Lösungen unvollständig:

- Folie 5: `1/x² < 0,01` hat die Lösung **|x| > 10**. Die Vorlage nannte nur x > 10.
- Folie 6: `1/x² > 10⁶` hat die Lösung **0 < |x| < 1/1000**. Die Vorlage nannte nur die positiven x.

Beide sind in `ch01_ganzrationale_funktionen.json` korrigiert und mit einem Hinweis versehen.

## Inhalte erweitern

Ein neues Kapitel ist eine JSON-Datei in `assets/content/` mit `id`, `number`, `title`, `subtitle` und genau 5 Kategorien à 5 Fragen (`value` 1 bis 5). Die Datei in `index.json` eintragen und `python3 tools/validate_content.py` ausführen. Für den Store eine neue Produkt-ID `unlock_<id>` anlegen.

Noch nicht enthalten, aber nach gleichem Schema ergänzbar: „Einführung in die analytische Geometrie“ und „Anwendungen der Differentialrechnung“.
