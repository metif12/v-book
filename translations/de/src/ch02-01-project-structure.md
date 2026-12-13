# Projektstruktur

Ein V-Projekt ist ein Verzeichnis. V kompiliert die `.v`-Dateien darin, findet Module in seinen Unterverzeichnissen und liest eine `v.mod` im Wurzelverzeichnis, wenn es den Namen und die Abhängigkeiten des Projekts wissen muss.

## Das kleinste Projekt

```
my_project/
├── v.mod
└── main.v
```

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

`module main` erklärt diese Datei zum Teil des ausführbaren Moduls; `fn main()` ist der Einstiegspunkt. Aus dem Ordner heraus baut und startet `v run .` das Programm.

## Module sind Verzeichnisse

Ein Unterverzeichnis ist ein Modul, und `module <name>` muss zum Verzeichnisnamen passen:

```
my_project/
├── main.v
├── math/
│   └── vector.v     // module math
└── text/
    └── wrap.v       // module text
```

```v ignore
import math

fn main() {
    println(math.add(2, 3))
}
```

Vs eigene Standardbibliothek folgt derselben Regel: `vlib/os/` ist `module os`. Der Modulsuchpfad ist zuerst der Projektordner, dann `vlib`, dann die globalen Modulordner - deshalb verdeckt ein lokales Modul ein installiertes Paket mit demselben Namen.

## v.mod

Das Manifest im Wurzelverzeichnis. Für eine einzelne Datei ist es optional, und für alles Veröffentlichte oder von Paketen Abhängige nützlich - siehe [v.mod](ch02-02-vmod.md).

## Tests liegen neben dem Code

Eine Datei, die auf `_test.v` endet, gehört zum selben Modul und wird von `v test .` ausgeführt:

```
my_project/
├── math/
│   ├── vector.v
│   └── vector_test.v
```

## Ein Projekt erstellen

```bash
v init
```

`v init` erzeugt das Gerüst eines Projekts im aktuellen Verzeichnis (es stellt ein paar Fragen): eine `main.v` mit Hello World, eine nach dem Ordner benannte `v.mod` und eine `.gitignore`. `v new my_project` macht dasselbe in einem neuen Ordner. Fügen Sie `--agents-md` hinzu, wenn Sie zusätzlich eine `AGENTS.md` für KI-Coding-Agenten möchten.

## Ein echtes Beispiel: dieses Buch

```
v-book/
├── v.mod                # the project manifest
├── src/                 # the book's Markdown pages
├── site/                # the site generator (V)
├── tools/               # CI gates (V scripts)
├── static/              # CSS, JS, images
└── translations/        # 16 translated editions
```

`v run site` startet den Generator in `site/`, einem Ordner mit `main.v` wie bei jedem anderen ausführbaren Projekt.

## Tiefer gehen

- `v run <dir>` führt die `main.v` eines Verzeichnisses aus - `v run .` für das aktuelle.
- Nur Dateien im selben Verzeichnis teilen ein Modul; Importe überschreiten Verzeichnisse.
- Plattformspezifischer Code liegt in Dateien `*_windows.v`, `*_linux.v` - V wählt automatisch die richtigen aus.
- Skripte mit der Endung `.vsh` sind ausführbare Werkzeuge, keine Projektmodule - so funktioniert `tools/code_check.vsh`.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `module foo` in einem Verzeichnis namens `bar` | Der Import löst zu nichts auf | Das Verzeichnis oder das Modul umbenennen |
| Zwei `main`-Funktionen in einem Modul | Kompilierfehler | Ein Einstiegspunkt pro Programm |
| `v run` in einem Unterverzeichnis ausführen | Es baut nur diesen Ordner und scheitert, wenn er keinen Einstiegspunkt hat | Aus dem Projektwurzelverzeichnis ausführen |

## Übungen

1. Erstellen Sie ein Projekt mit `v init`, fügen Sie ein Modul `greet/` hinzu und importieren Sie es aus `main.v`.
2. Führen Sie `v run .` vom Wurzelverzeichnis aus aus, dann aus `greet/` heraus, und vergleichen Sie.
3. Wo sucht `v test .` nach Tests?

## Weiter

[v.mod](ch02-02-vmod.md)
