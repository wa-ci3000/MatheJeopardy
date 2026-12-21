# Antworten für die Store-Konsolen

Alle Angaben entsprechen dem Stand des Codes. Vor dem Absenden bitte mit dem tatsächlichen Verhalten der fertigen App abgleichen.

## Zielgruppe und Altersfreigabe

**Google Play Console → Zielgruppe und Inhalt:** Zielgruppe „16–17 Jahre“ und „18 Jahre und älter“. Keine Auswahl für Kinder unter 13.

**Apple App Store Connect → Altersfreigabe:** Apple ermittelt die Freigabe über den Fragebogen anhand der Inhalte und Funktionen, nicht anhand einer Zielgruppe. Bei einem reinen Mathe-Quiz mit Werbung ergibt sich voraussichtlich 4+. Das ist korrekt, auch wenn sich die App an 16+ richtet. Werbung im Fragebogen angeben.

## Datenschutz-URL (in beiden Stores)

https://wa-ci3000.github.io/MatheJeopardy/datenschutz.html

Support-URL: https://wa-ci3000.github.io/MatheJeopardy/impressum.html

## Google Play: Datensicherheit (Data safety)

| Frage | Antwort |
|---|---|
| Erhebt oder teilt die App Nutzerdaten? | Ja (nur Werbung und Käufe, siehe unten) |
| Daten bei der Übertragung verschlüsselt? | Ja |
| Nutzer können Löschung verlangen? | Ja, durch Deinstallation oder per E-Mail (Datenschutzerklärung) |
| Gerätekennungen (Werbe-ID) | Erhoben, geteilt mit Google für Werbung, nicht personalisiert, optional |
| Geräte- und andere IDs / IP-Adresse / Gerätedaten | Erhoben und geteilt für Werbung und Betrugsprävention |
| Käufe | Verarbeitet über Google Play, nicht an den Entwickler übermittelt |
| Persönliche Daten (Name, E-Mail, Standort usw.) | Nicht erhoben |
| Gesundheits-, Standort-, Kontakt- und Fotodaten | Nicht erhoben |

Die Konsole fragt zusätzlich nach Werbe-SDKs: Google AdMob ist angegeben. Die Werbung ist als nicht personalisiert konfiguriert.

## Apple App Store: App-Datenschutz (App Privacy)

| Datentyp | Erhoben | Verwendung | Mit Nutzer verknüpft | Für Tracking |
|---|---|---|---|---|
| Gerätekennung (Werbe-ID nur Android, auf iOS nicht genutzt) | Ja, durch AdMob | Werbung | Nein | Nein |
| Nutzungs- und Diagnosedaten | Nein | | | |
| Käufe | Nein (über Apple abgewickelt) | | | |

Tracking: Die App verfolgt keine Nutzer über Apps und Webseiten anderer Unternehmen im Sinne von Apples Definition und fragt keine ATT-Erlaubnis ab. Diese Einordnung vor dem Absenden mit dem Xcode-Datenschutzbericht prüfen.

## In-App-Produkte (Nicht-Verbrauchsprodukte)

| Produkt-ID | Anzeigename | Beschreibung | Vorschlag Preis |
|---|---|---|---|
| `unlock_ch02_trigonometrie` | Kapitel 2: Trigonometrische Funktionen | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch03_binomialverteilung` | Kapitel 3: Binomialverteilung | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch04_differentialrechnung` | Kapitel 4: Einführung in die Differentialrechnung | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch05_natuerliche_zahlen` | Klasse 5: Natürliche Zahlen & Geometrie | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch06_brueche_dezimalzahlen` | Klasse 6: Brüche, Dezimalzahlen & rationale Zahlen | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch07_prozent_gleichungen` | Klasse 7: Prozent, Zuordnungen & Gleichungen | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch08_potenzen_pythagoras` | Klasse 8: Potenzen, Pythagoras & lineare Funktionen | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_ch09_quadratisch_aehnlich` | Klasse 9: Quadratische Funktionen & Ähnlichkeit | Schaltet das Kapitel dauerhaft frei, ohne Werbung. | 1,99 € |
| `unlock_alle_kapitel` | Alle Kapitel | Schaltet alle Kapitel dauerhaft frei, ohne Werbung. | 9,99 € |

Die Produkt-IDs müssen exakt so angelegt werden, sonst findet die App die Produkte nicht.

## Kurzbeschreibung (max. 80 Zeichen)

Mathe-Quiz im Jeopardy-Stil für Klasse 5 bis 10 am Gymnasium BW.

## Beschreibung (Vorschlag)

MatheJeopardy macht Mathe zum Spiel: Wähle eine Frage aus dem Spielfeld, löse sie, und sammle Punkte mit deinem Team. Kapitel 1 (Ganzrationale Funktionen) ist kostenlos. Insgesamt gibt es 9 Kapitel mit 235 Fragen für die Klassen 5 bis 10. Weitere Kapitel schaltest du einmal frei oder durch das Ansehen von 5 Werbungen. Keine Anmeldung, keine personalisierte Werbung.
