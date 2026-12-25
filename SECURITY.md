# Sicherheitsrichtlinie

## Unterstützte Versionen

Während der frühen Entwicklung wird nur der aktuelle Entwicklungsstand unterstützt.

## Meldung einer Schwachstelle

Bitte veröffentliche ausnutzbare Sicherheitsdetails nicht in einem öffentlichen Issue. Nutze GitHub Private Vulnerability Reporting, sofern für das Repository aktiviert. Wenn es nicht verfügbar ist, kontaktiere die Maintainer über einen vertraulichen Kanal, der im GitHub-Profil des Projekts veröffentlicht wird. Sende keine privaten Fotos oder Mediathekdateien.

Bitte beschreibe betroffene Version/Commit, Voraussetzungen, mögliche Auswirkungen und eine sichere Reproduktion mit synthetischen Beispieldaten. Wir bestätigen den Eingang und koordinieren eine verantwortungsvolle Veröffentlichung.

## Sicherheitsziele

PhotoCurator verarbeitet Bilddaten lokal. Analysecode darf keine Schreib- oder Löschoperationen ausführen. Änderungen an Apple Fotos müssen über unterstützte APIs, least-privilege Berechtigungen und ausdrückliche Nutzerbestätigung erfolgen. Sicherheitsrelevante Änderungen brauchen Tests und menschliches Review.
