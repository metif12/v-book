# Einleitung

*Das V-Programmierhandbuch* ist ein umfassender Leitfaden für die [V-Programmiersprache](https://vlang.io) - eine einfache, schnelle, sichere, kompilierte Sprache zur Entwicklung wartbarer Software.

## Was V ist

V ist eine kleine, statisch typisierte Sprache, die über C zu nativen Binaries kompiliert (und mit einem Flag zu JavaScript oder nativem Maschinencode). Sie ist darauf ausgelegt, an einem Wochenende erlernbar zu sein und trotzdem für echte Systeme verwendet zu werden: Webserver, Kommandozeilenwerkzeuge, Compiler.

- **Einfach** - ein Weg, die meisten Dinge zu schreiben, keine Vererbung, minimaler Zeremonieaufwand.
- **Schnell** - der Compiler ist schnell, und Programme laufen so schnell wie ihr C.
- **Sicher** - standardmäßig kein null (`?T` und `!T` stattdessen), unveränderliche Variablen als Standard, Bereichsprüfung für Arrays.
- **Wartbar** - eine kleine Sprache mit einer reichen Standardbibliothek.

## Wo anfangen

Das [Vorwort](preface.md) erklärt, für wen das Buch gedacht ist, die Lesepfade
und die Konventionen der Codebeispiele. Kurz gesagt: Lesen Sie die Kapitel der
Reihe nach, führen Sie die Beispiele aus, und behandeln Sie jede Seite als
Nachschlagewerk, zu dem Sie zurückkehren können.

## Vs Philosophie auf einer Seite

Vs Design folgt vier Worten - einfach, schnell, sicher, wartbar. Die Seite
[Vs Philosophie und Ziele](v-philosophy.md) entfaltet sie und erklärt die
Abwägungen hinter den Sprachregeln, die Sie gleich kennenlernen werden.

## Versionen und Genauigkeit

Dieses Buch bezieht sich auf **V 0.5.x** (0.5.3 während dieser Überarbeitung). In der 0.5-Serie hinzugefügte Funktionen sind als solche gekennzeichnet. V ist noch vor 1.0, daher können sich kleine Details ändern - jede Aussage hier wurde gegen den Compiler geprüft, und wenn auf Ihrer Maschine etwas anders aussieht, ist der Compiler die Quelle der Wahrheit.

## Übersetzungen

Dieses Buch ist in 16 Sprachen verfügbar. Siehe [Anhang F](appendix-f-translations.md) für die vollständige Liste.

## Mitwirken

Dieses Buch ist ein Community-Projekt. Siehe [das GitHub-Repository](https://github.com/metif12/v-book), um zu erfahren, wie Sie beitragen können.
