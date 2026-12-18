# Vorwort

Dieses Buch lehrt die Programmiersprache V durch den Bau von Programmen, eine
kleine Idee nach der anderen. Es ist für Menschen geschrieben, die durch Tun
lernen: Jedes Konzept kommt mit Code, den Sie ausführen können, und der Code in
diesem Buch wird vom V-Compiler selbst getestet.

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

## Wie man dieses Buch liest

Das Buch hat vier Teile:

- **Teil I: Erste Schritte** - V installieren, Ihr erstes Programm schreiben und
  die Form eines V-Projekts kennenlernen.
- **Teil II: Häufige Programmierkonzepte** - Variablen, Typen, Funktionen,
  Kontrollfluss, Speicher, Structs, Enums, Module, Collections und
  Fehlerbehandlung.
- **Teil III: Fortgeschrittenes V** - Generics, Testen, Nebenläufigkeit,
  Webentwicklung, C-Interop, Werkzeuge und vollständige Projekte.
- **Anhänge** - Referenzen zu Schlüsselwörtern, Operatoren und Syntax, die Karte
  der Standardbibliothek, Übungen und Übersetzungen.

Kapitel bauen aufeinander auf, aber jede Seite steht für sich allein, wenn Sie
etwas nachschlagen müssen. Die [V-Roadmap](roadmap.md) macht aus dem Buch einen
Weg: Sie nennt die Reihenfolge, in der man die Dinge liest, und die Projekte, die
man unterwegs baut.

Einige Konventionen wiederholen sich in jedem Kapitel:

- **Tabellen** fassen die Regeln zusammen, die eine Seite gerade erklärt hat.
- **Tiefer gehen**-Abschnitte behandeln Details, die Sie beim ersten Lesen
  überspringen können.
- **Häufige Fehler** listet die Fehler auf, die tatsächlich passieren, samt
  Korrektur.
- **Übungen** am Ende einer Seite sind optionale Praxis.
- **Weiter** verlinkt auf die folgende Seite.

## Codebeispiele

Jeder V-Codeblock in diesem Buch wird in CI automatisch kompiliert und
ausgeführt:

- `v`-Blöcke werden kompiliert und ausgeführt.
- `v ignore`-Blöcke werden nicht kompiliert (Pseudocode oder unvollständige
  Beispiele).
- `v no_run`-Blöcke werden kompiliert, aber nicht ausgeführt (Beispiele, die
  blockieren oder Eingaben erfordern würden).
- `output`-Blöcke zeigen genau, was der Block darüber ausgibt - und CI schlägt
  fehl, wenn Programm und gezeigte Ausgabe nicht übereinstimmen.

Shell-Befehle erscheinen in `bash`-Blöcken; sie sind für Ihr Terminal gedacht,
nicht für den Tester. Um ein Beispiel selbst auszuführen, legen Sie es in eine
Datei und führen Sie sie aus:

```bash
v run main.v
```

## Die Website

Das Buch ist auch eine Website, die aus demselben Markdown von einem in V
geschriebenen Programm erzeugt wird. Die linke Seitenleiste ist das
Inhaltsverzeichnis, `Ctrl`/`Cmd`+`K` (oder `/`) öffnet die Suche, und das Theme
folgt Ihrem System, bis Sie hell oder dunkel wählen. Das Sprachmenü hält Sie auf
derselben Seite, wenn eine Übersetzung existiert, und die Website funktioniert
offline, sobald Sie sie einmal geöffnet haben.

## Versionen und Genauigkeit

Dieses Buch bezieht sich auf **V 0.5.x** (0.5.3 während dieser Überarbeitung).
In der 0.5-Serie hinzugefügte Funktionen sind als solche gekennzeichnet. V ist
noch vor 1.0, daher können sich kleine Details ändern: Jede Aussage hier wurde
gegen den Compiler geprüft, und wenn auf Ihrer Maschine etwas anders aussieht,
ist der Compiler die Quelle der Wahrheit.

## Übersetzungen

Dieses Buch ist in 16 Sprachen neben Englisch verfügbar. Siehe
[Anhang F](appendix-f-translations.md) für die Liste und den Stand jeder
Übersetzung.

## Mitwirken

Dieses Buch ist ein Community-Projekt. Der Quelltext, der Issue-Tracker und die
Übersetzungsanleitung liegen in
[dem GitHub-Repository](https://github.com/metif12/v-book). Korrekturen, neue
Übungen und Übersetzungshilfe sind alle willkommen.
