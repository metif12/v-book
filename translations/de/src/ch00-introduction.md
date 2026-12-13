# Einleitung

*Das V-Programmierhandbuch* ist ein umfassender Leitfaden für die [V-Programmiersprache](https://vlang.io) - eine einfache, schnelle, sichere, kompilierte Sprache zur Entwicklung wartbarer Software.

## Was V ist

V ist eine kleine, statisch typisierte Sprache, die über C zu nativen Binaries kompiliert (und mit einem Flag zu JavaScript oder nativem Maschinencode). Sie ist darauf ausgelegt, an einem Wochenende erlernbar zu sein und trotzdem für echte Systeme verwendet zu werden: Webserver, Kommandozeilenwerkzeuge, Compiler.

- **Einfach** - ein Weg, die meisten Dinge zu schreiben, keine Vererbung, minimaler Zeremonieaufwand.
- **Schnell** - der Compiler ist schnell, und Programme laufen so schnell wie ihr C.
- **Sicher** - standardmäßig kein null (`?T` und `!T` stattdessen), unveränderliche Variablen als Standard, Bereichsprüfung für Arrays.
- **Wartbar** - eine kleine Sprache mit einer reichen Standardbibliothek.

## Für wen dieses Buch ist

Beide Arten von Lesern:

- **Neu in der Programmierung oder in V** - lesen Sie die Kapitel der Reihe nach und hören Sie vor den Abschnitten *Tiefer gehen* auf.
- **Erfahrene Programmierer** - jede Seite ist zugleich Nachschlagewerk: springen Sie zu den Tabellen, den Abschnitten *Tiefer gehen* und den Anhängen.

V-Kenntnisse werden nicht vorausgesetzt. Erfahrung mit einer anderen Sprache macht die frühen Kapitel schnell.

## Wie man dieses Buch verwendet

Das Buch ist in Teile gegliedert:

- **Teil I: Erste Schritte** - V installieren, Ihr erstes Programm schreiben, die Projektstruktur verstehen.
- **Teil II: Häufige Programmierkonzepte** - Variablen, Typen, Funktionen, Kontrollfluss, Speicher, Structs, Enums, Module, Collections, Fehlerbehandlung.
- **Teil III: Fortgeschrittenes V** - Generics, Testen, Nebenläufigkeit, Webentwicklung, C-Interop, fortgeschrittene Merkmale, Werkzeuge und vollständige Projekte.
- **Anhänge** - Referenzen zu Schlüsselwörtern, Operatoren und Syntax, die Karte der Standardbibliothek, Übungen und Übersetzungen.

Jedes Kapitel baut auf den vorherigen auf, aber jede Seite steht auch für sich allein, wenn Sie etwas nachschlagen möchten.

## Codebeispiele

Jeder V-Codeblock in diesem Buch wird in CI automatisch kompiliert und ausgeführt:

- `v`-Blöcke werden kompiliert und ausgeführt.
- `v ignore`-Blöcke werden nicht kompiliert (Pseudocode oder unvollständige Beispiele).
- `v no_run`-Blöcke werden kompiliert, aber nicht ausgeführt (Beispiele, die blockieren oder Eingaben erfordern würden).
- `output`-Blöcke zeigen genau, was der Block darüber ausgibt - und CI schlägt fehl, wenn Programm und gezeigte Ausgabe nicht übereinstimmen.

## Versionen und Genauigkeit

Dieses Buch bezieht sich auf **V 0.5.x** (0.5.3 während dieser Überarbeitung). In der 0.5-Serie hinzugefügte Funktionen sind als solche gekennzeichnet. V ist noch vor 1.0, daher können sich kleine Details ändern - jede Aussage hier wurde gegen den Compiler geprüft, und wenn auf Ihrer Maschine etwas anders aussieht, ist der Compiler die Quelle der Wahrheit.

## Übersetzungen

Dieses Buch ist in 16 Sprachen verfügbar. Siehe [Anhang F](appendix-f-translations.md) für die vollständige Liste.

## Mitwirken

Dieses Buch ist ein Community-Projekt. Siehe [das GitHub-Repository](https://github.com/metif12/v-book), um zu erfahren, wie Sie beitragen können.
