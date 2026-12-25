# Architekturvorschlag

## Ziel und Grenzen

PhotoCurator ist eine native macOS-App zur lokalen Analyse einer Apple-Fotomediathek. Die Analyse erzeugt nachvollziehbare Befunde und Vorschläge. Sie darf keine Löschung auslösen. Eine spätere, getrennte Review-Komponente kann bestätigte Aktionen über unterstützte Photos-Framework-APIs ausführen.

## Schichten

1. **App/UI (SwiftUI):** Dashboard, Fortschritt, Ergebnisgruppen und explizite Review-Oberfläche. Views enthalten keine Photos-Zugriffe und keine Analysealgorithmen.
2. **Anwendungsfälle:** Orchestrieren Scan, Pause/Abbruch, Fortschritt und Ergebniszusammenstellung. Abhängigkeiten werden über Protokolle injiziert.
3. **Domain:** Asset-Identität, Analysebefunde, Ähnlichkeitsgruppen, Qualitätsmerkmale und Löschvorschläge. Reine Swift-Typen ohne UI- oder Apple-Framework-Abhängigkeit, wo praktikabel.
4. **Analyseadapter:** Photos Framework liefert Asset-Referenzen und Bilddaten; Vision/Core Image berechnen lokale Merkmale. Exakte Duplikate werden über kryptografische Hashes der verfügbaren Originaldaten geprüft. Ähnlichkeit und Qualität bleiben getrennte Signale mit Version und Konfidenz.
5. **Persistenz:** SQLite speichert versionierte Analyse-Metadaten und Cachezustand, nicht ungefragt Bilddateien. Datenbankzugriffe laufen hinter einem Repository-Protokoll. Schema-Migrationen und Cache-Neuaufbau werden explizit behandelt.
6. **Aktionen:** Eigenständiger, späterer Photos-Schreibadapter. Er nimmt ausschließlich vom Nutzer bestätigte, konkret referenzierte Aktionen an. Analysecode erhält keinen Schreibadapter.

## Datenfluss

`Photos authorization → Asset enumeration → local analysis → findings/groups → human review → explicit confirmation → Photos change request`

Keine Stufe überspringt die Bestätigung. Abbruch, erneuter Scan und veraltete Asset-Referenzen müssen sichere Zustände sein. Berechtigungen werden nach dem Prinzip der geringsten Rechte angefragt; Bilddaten und abgeleitete Merkmale verlassen das Gerät nicht.

## Vorschlag für Module

Zunächst ein Swift Package mit Targets `PhotoCurator` (App), später `PhotoCuratorDomain`, `PhotoCuratorAnalysis`, `PhotoCuratorPersistence` sowie passende Testtargets. Die Aufteilung wird eingeführt, wenn konkrete Schnittstellen und unabhängige Tests sie rechtfertigen, statt leere Module vorzubauen.

## Build-Entscheidung für den Start

Die Startversion verwendet Swift Package Manager und ein SwiftUI-Executable. Das ist mit Swift 6 und XCTest lokal baubar. Für Release-Verteilung werden zusätzlich ein signiertes `.app`-Bundle, Sandbox-/Entitlement-Entscheidungen, Privacy Usage Descriptions, Notarisierung und vermutlich ein Xcode-Projekt oder ein reproduzierbarer Bundle-Schritt benötigt. Diese Punkte sind nicht Bestandteil des ersten Gerüsts.

## Ähnliche Projekte und Abgrenzung

Eine erste Websuche (25.12.2026) fand mehrere nahe Projekte:

- [photocull](https://github.com/maciejjedrzejczyk/photocull): Qualitäts- und Duplikatprüfung für macOS-Bibliotheken, inklusive unscharfer/dunkler Bilder und Photos-Integration.
- [snapsift](https://github.com/CVERInc/snapsift): macOS-Review von ähnlichen Serien/near-duplicates mit Apple Photos Bezug.
- [PhotoSort](https://github.com/duartebarbosadev/PhotoSort): Desktop-Culling, unscharfe Fotos und Duplikate, primär datei-/ordnerorientiert.
- [Photo-Curator](https://github.com/kotyzap/Photo-Curator): plattformübergreifendes lokales Sortieren, Duplikatgruppierung und Ranking.
- [PhotoSweeper](https://overmacs.com/photosweeper/): kommerzielles macOS-Werkzeug für exakte und ähnliche Fotos, einschließlich Apple Photos.

Die Produktidee ist somit nicht neu. Eine tragfähige Differenzierung könnte in nativer Bedienung, klarer Trennung von Befund und destruktiver Aktion, nachvollziehbaren lokalen Signalen, Datenschutz und einer sicheren Apple-Photos-Review liegen. Das ist noch zu validieren. Vor Übernahme von Code oder Assets müssen Lizenz, Wartungsstatus und Abhängigkeiten separat geprüft werden; hier wurde kein Code übernommen.

## Offene Entscheidungen und Einschränkungen

- Mindest-macOS-Version (vorläufig macOS 14 für das Package).
- Ob nur Apple Photos oder später auch ausgewählte Ordner unterstützt werden.
- Identität eines Assets über Bearbeitungen, Live Photos, RAW/JPEG-Paare und iCloud-optimierte Originale.
- Schwellenwerte und erklärbare Bewertung für Unschärfe, Ähnlichkeit und „beste Aufnahme“; Ergebnisse müssen als Vorschläge behandelt werden.
- SQLite-Bibliothek, Verschlüsselungs-/Dateischutzmodell und Speicher-/Löschfristen für Cache-Daten.
- Photos-Schreibrechte und Review-Flow, einschließlich Umgang mit Assets, die sich seit dem Scan verändert haben.
- GPL-3.0-or-later Kompatibilität aller späteren Drittanbieter-Abhängigkeiten.
- Die lokale Umgebung hat Swift 6.4.2, aber kein vollständiges Xcode. Simulator, Xcode-Projektbuild, Signierung und notarisiertes Bundle können hier nicht verifiziert werden.
