# Regeln für menschliche Entwickler und KI-Agenten

- Lies zuerst `README.md`, `docs/ARCHITECTURE.md` und relevante bestehende Tests.
- Halte Analyse, Ergebnisdarstellung und Photos-Schreibaktionen getrennt. Analyse darf keine Löschung oder Änderung auslösen.
- Arbeite ausschließlich mit unterstützten Apple APIs. Greife nie direkt auf interne Photos-Datenbanken oder private Frameworks zu.
- Alle Bildanalysen bleiben lokal. Keine Telemetrie, Uploads oder Cloud-Abhängigkeit ohne dokumentierte Produktentscheidung.
- Jede destruktive Aktion braucht eine konkrete menschliche Bestätigung und muss über eine klar getrennte Aktionsschnittstelle laufen.
- Neue Algorithmen brauchen Tests für Grenzfälle und dokumentierte Grenzen. Keine stillen automatischen Löschungen.
- Swift 6 Concurrency-Regeln beachten; gemeinsam genutzten Zustand explizit isolieren.
- Abhängigkeiten minimieren und deren Lizenz-/Datenschutzwirkung prüfen.
- Dokumentation und offene Entscheidungen mit jeder relevanten Architekturänderung aktualisieren.
- KI-generierte Beiträge im Pull Request transparent kennzeichnen. Jeder Pull Request braucht erfolgreiche Tests und menschliches Review.
- Keine echten Fotomediatheken für Tests verwenden. Nutze synthetische Fixtures oder Mock-Protokolle.
