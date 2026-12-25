# PhotoCurator

Native macOS-Anwendung zum lokalen, nachvollziehbaren Aufräumen großer Fotomediatheken. PhotoCurator soll unscharfe Bilder, exakte Duplikate, ähnliche Serien und Screenshots finden und sichere Review-Vorschläge machen. Es löscht niemals automatisch.

## Architektur

Die Architektur trennt SwiftUI-Oberfläche, Anwendungsfälle, Analyse, Persistenz und Photos-Schreibaktionen. Bildanalyse läuft lokal mit Apple Frameworks. Nur ausdrücklich bestätigte Aktionen dürfen später Änderungen an der Mediathek anfordern. Details und offene Entscheidungen stehen in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Entwicklungsstatus

Dieses Repository enthält ein minimales SwiftUI-Dashboard und die Projektgrundlage. Es greift noch nicht auf Apple Fotos zu und verändert keine Fotodaten.

## Voraussetzungen und Start

- macOS 14 oder neuer
- Swift 6 / Swift Package Manager

```sh
swift run
```

Tests ausführen:

```sh
swift test
```

Für Xcode-spezifische Funktionen, Simulator, Signierung und Release-Bundles wird eine vollständige Xcode-Installation benötigt. GitHub Actions verwendet macOS und Xcode.

## Datenschutz und Sicherheit

Analyse ist lokal geplant. Es gibt keine automatische Löschung. Sicherheitsprobleme bitte vertraulich gemäß [SECURITY.md](SECURITY.md) melden.

## Mitwirken

Beiträge von Menschen und KI-Agenten sind willkommen. Lies [CONTRIBUTING.md](CONTRIBUTING.md) und [AGENTS.md](AGENTS.md). Pull Requests benötigen Tests und menschliches Review; KI-Unterstützung muss offengelegt werden.

## Lizenz

GPL-3.0-or-later. Siehe [LICENSE](LICENSE).
