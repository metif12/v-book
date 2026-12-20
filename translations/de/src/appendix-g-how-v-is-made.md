# Anhang G: Wie V gemacht wird

V ist in V geschrieben. Der Compiler, den Sie ausführen, ist ein V-Programm, das sich selbst kompiliert - eine Eigenschaft namens *Self-Hosting* - und die ganze Toolchain wird als Quellcode ausgeliefert, den Sie lesen können.

## Die Pipeline

Ein Compiler verwandelt Text in ein anderes Programm. V tut das in Stufen, jede ein Verzeichnis unter `vlib/v/`:

| Stufe | Verzeichnis | Aufgabe |
|---|---|---|
| Scan | `scanner/`, `token/` | Quelltext in Tokens zerlegen |
| Parse | `parser/` | Den Syntaxbaum aufbauen |
| Check | `checker/` | Typen prüfen und Fehler melden |
| Transform | `transform/`, `markused/` | Den Baum umschreiben und ausdünnen |
| Generate | `gen/` | Die Zielsprache ausgeben |

Der Compiler, der diese Pipeline ausführt, ist **V3**, seit V 0.5.3 der Standard. Der ältere Kompatibilitätscompiler und sein Flag `-new-compiler` wurden in dieser Version entfernt.

Die Ausgabe geht an eines der Backends in `gen/`:

- `gen/c/` - das Haupt-C-Backend: V-Quellcode wird zu C, dann baut ein C-Compiler die Binary.
- `gen/js/` - JavaScript-Ausgabe für `-b js`.
- `gen/amd64/`, `gen/arm64/` - native Maschinencode-Backends.
- `gen/wasm/` - WebAssembly.
- `gen/v/` - ein V-zu-V-Generator.

Standardmäßig kompiliert V über C mit dem mitgelieferten TCC für schnelle Builds; `-cc gcc` oder `-cc clang` wechselt den C-Compiler, und `-b js` oder `-b native` wechselt das Backend.

Sie können das erzeugte C selbst sehen:

```bash
v -o program.c program.v    # write the C instead of a binary
```

Derselbe Befehl auf den Quellcode des Compilers selbst gerichtet erzeugt das C des Compilers - so wurde die Bootstrap-Datei unten gemacht.

## Bootstrapping und v self

`vc/v.c` ist eine erzeugte C-Version des Compilers, die im Repository eingecheckt ist. Es existiert, damit V von einem einfachen C-Compiler gebaut werden kann, bevor irgendein V-Compiler existiert:

1. Ein C-Compiler baut `vc/v.c` zu einem funktionierenden `v`.
2. Dieses `v` kompiliert die echten V-Quellen.
3. `./v self` baut den Compiler aus seinem eigenen Quellcode neu.

## Die Kommandozeilenwerkzeuge

| Verzeichnis | Was es ist |
|---|---|
| `cmd/v/` | Das `v`-Frontend: Argumentparsing und Dispatch |
| `cmd/tools/` | Die Werkzeuge hinter Unterbefehlen: `vpm`, `vcreate` (`v new`/`v init`), `vdoc` und mehr |
| `vlib/v/driver/` | Der Compiler-Treiber: führt die Pipeline und die Backends aus |

Die Werkzeuge sind gewöhnliche V-Programme: `v install` führt das `vpm`-Werkzeug aus, genau wie die `tools/`-Skripte dieses Buchs.

## Die Testsuite ist die Spezifikation

V hat noch keine formale Sprachspezifikation. Die Referenz sind `doc/docs.md` plus die Tests des Compilers:

- `vlib/v/tests/` - Sprachverhalten, ein kleines Programm pro Merkmal.
- `vlib/v/parser/tests/`, `vlib/v/checker/tests/` - erwartete Diagnosen.
- `vlib/v/slow_tests/` - größere, langsamere Fälle.

Wenn Dokumentation und Implementierung sich widersprechen, sind der Compiler und seine Tests die Quelle der Wahrheit - deshalb wurde jede Aussage in diesem Buch gegen den Compiler geprüft.

## Den Quellcode lesen

Der Compiler ist klein genug zum Durchblättern:

1. Beginnen Sie mit `cmd/v/v.v` - dem Einstiegspunkt.
2. Folgen Sie einem Befehl, zum Beispiel `v run file.v`, nach `vlib/v/driver/`.
3. Lesen Sie `scanner` → `parser` → `checker` → `gen/c` in dieser Reihenfolge.

Jedes Modul unter `vlib/` folgt denselben Regeln, die dieses Buch lehrt: Ein Verzeichnis ist ein Modul, und `module <name>` passt dazu.

## Weiter

[Appendix H: Exercises](appendix-h-exercises.md)
