# Vorwort

Dieses Buch lehrt die Programmiersprache V durch den Bau von Programmen, eine
kleine Idee nach der anderen. Es ist für Menschen geschrieben, die durch Tun
lernen: Jedes Konzept kommt mit Code, den Sie ausführen können.

## Für wen dieses Buch ist

Zwei Arten von Lesern:

- **Neu in V** - lesen Sie die Kapitel der Reihe nach, führen Sie die Beispiele
  aus, sobald Sie ihnen begegnen, und hören Sie beim ersten Durchgang vor den
  mit *Tiefer gehen* markierten Abschnitten auf.
- **Erfahrene Programmierer** - jede Seite funktioniert auch als Nachschlagewerk.
  Springen Sie zu den Tabellen, den Abschnitten *Tiefer gehen* und den Anhängen
  und kommen Sie für die Kapitel zurück, die neu für Sie sind.

V-Kenntnisse werden nicht vorausgesetzt. Erfahrung mit einer anderen Sprache -
besonders Go, C, Rust oder Python - macht die frühen Kapitel schnell, aber die
Sprachregeln werden von Anfang an erklärt.

## Wie dieses Buch aufgebaut ist

Das Buch hat vier Teile:

- **Teil I: Erste Schritte** - V installieren, Ihr erstes Programm schreiben und
  die Form eines V-Projekts kennenlernen.
- **Teil II: Häufige Programmierkonzepte** - Variablen, Typen, Funktionen,
  Kontrollfluss, Speicher, Structs, Enums, Module, Collections und
  Fehlerbehandlung.
- **Teil III: Fortgeschrittenes V** - Generics, Testen, Nebenläufigkeit,
  Webentwicklung, C-Interop, Werkzeuge und vollständige Projekte.
- **Anhänge** - Referenzen zu Schlüsselwörtern, Operatoren und Syntax, die Karte
  der Standardbibliothek, Übungen, eine Geschichte von V und Übersetzungen.

Kapitel bauen aufeinander auf, aber jede Seite steht für sich allein, wenn Sie
etwas nachschlagen müssen. Die [V-Roadmap](roadmap.md) macht aus dem Buch einen
Weg: Sie nennt die Reihenfolge, in der man die Dinge liest, und die Projekte, die
man unterwegs baut.

## Wie man eine Seite liest

Einige Konventionen wiederholen sich in jedem Kapitel:

- **Tabellen** fassen die Regeln zusammen, die eine Seite gerade erklärt hat.
- **Tiefer gehen**-Abschnitte behandeln Details, die Sie beim ersten Lesen
  überspringen können.
- **Häufige Fehler** listet die Fehler auf, die tatsächlich passieren, samt
  Korrektur.
- **Übungen** am Ende einer Seite sind optionale Praxis.
- **Weiter** verlinkt auf die folgende Seite.

## Codebeispiele

- `v`-Blöcke sind vollständige V-Programme, die Sie ausführen können.
- `v ignore`-Blöcke sind Pseudocode oder unvollständige Beispiele - nicht zum
  Ausführen gedacht.
- `v no_run`-Blöcke sind vollständig, würden aber blockieren oder Eingaben
  erfordern, deshalb werden sie gezeigt, ohne ausgeführt zu werden.
- `output`-Blöcke zeigen genau, was der Block darüber ausgibt.

Shell-Befehle erscheinen in `bash`-Blöcken; sie sind für Ihr Terminal gedacht.
Um ein Beispiel selbst auszuführen, legen Sie es in eine Datei und führen Sie
sie aus:

```bash
v run main.v
```

Dieses Buch bezieht sich auf **V 0.5.x** (0.5.3 während dieser Überarbeitung),
und in der 0.5-Serie hinzugefügte Funktionen sind als solche gekennzeichnet. V
ist noch vor 1.0, daher können sich kleine Details ändern - wenn auf Ihrer
Maschine etwas anders aussieht, ist der Compiler die Quelle der Wahrheit.

## Die Website benutzen

Das Buch ist auch eine Website. Die linke Seitenleiste ist das
Inhaltsverzeichnis, `Ctrl`/`Cmd`+`K` (oder `/`) öffnet die Suche, und das Theme
folgt Ihrem System, bis Sie hell, Sepia, gedimmt oder dunkel wählen. Das
Sprachmenü hält Sie auf derselben Seite, wenn eine Übersetzung existiert, und
die Website funktioniert offline, sobald Sie sie einmal geöffnet haben.

## Übersetzungen

Dieses Buch ist in 16 Sprachen neben Englisch verfügbar. Siehe
[Anhang F](appendix-f-translations.md) für die Liste und den Stand jeder
Übersetzung.

## Mitwirken

Korrekturen, neue Übungen und Übersetzungshilfe sind willkommen. Siehe
[Anhang J](appendix-j-how-this-book-is-made.md) dafür, wie das Buch gebaut wird
und wo der Quelltext liegt.
