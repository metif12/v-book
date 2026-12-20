# Kapitel 17: Werkzeuge

Der Befehl `v` ist eine Toolchain, nicht nur ein Compiler. Dieses Kapitel behandelt die Befehle, nach denen Sie tatsächlich greifen werden, was jeder tut und was er ausgibt.


## In diesem Kapitel

- [Alltagsbefehle](ch17-01-everyday-commands.md)
- [Debuggen und Skripte](ch17-02-debugging-and-scripts.md)
- [Einen Ausdruck dumpen](ch17-03-dumping-an-expression.md)
- [GPU-Shader](ch17-04-gpu-shaders.md)
- [Working with Coding Agents](ch17-05-working-with-coding-agents.md)

## Pakete und Werkzeuge

Module werden von [VPM](https://vpm.url4e.com) nach `~/.vmodules` installiert:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

Für ein Projekt aufgelöste Abhängigkeiten werden in `v.mod.lock` festgehalten, und `v install --locked` weigert sich, sie anders aufzulösen.

`v link` verlinkt das aktuelle Projekt per Symlink nach `~/.vmodules`, so entwickeln Sie ein Modul und verwenden es gleichzeitig. `v unlink` macht das rückgängig.

`v tool NAME` baut und führt ein Werkzeugmodul nach Namen aus, so wie ein Import es auflösen würde - kein Pfad, den man sich merken muss:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| `v fmt` ausführen und erwarten, dass die Datei sich ändert | Der formatierte Quellcode wird ausgegeben | `v fmt -w` verwenden |
| `v fmt -c` als einzige CI-Schranke verwenden | Es ist schneller, aber ungenauer als `-verify` | `-verify` in CI verwenden |
| Ein Tippfehler in `-run-only` | Nichts passt, und V meldet Erfolg mit 0 Tests | Das Muster und die Gesamtzahl prüfen |
| Erwarten, dass `v -check` C-Fehler fängt | Nur V-Code wird geparst und geprüft | Zusätzlich einen echten Build machen |
| `v up` in einer CI-Pipeline | Es ändert den Compiler unter dem Build | Eine Version pinnen |
| `v doctor` in einem Bug-Bericht als optional ansehen | Es trägt die Warnungen über vlib/Compiler-Mismatch | Ganz einfügen |
| `v watch` in einem Skript ausführen | Es läuft weiter und wiederholt bei jeder Änderung | In einem Terminal ausführen |
| Ein Coverage-Verzeichnis wiederverwenden | Zähler werden angehängt, der Bericht ist also veraltet | Zwischen Läufen löschen |
| Farbcodierte Diagnosen in einem Skript parsen | ANSI-Escapes verunreinigen den Text | `-nocolor`, oder `-json-errors` für Struktur |
| Erwarten, dass `v mcp install` ein Token braucht | Der Eintrag benennt den Compiler, sonst nichts | Nichts zu konfigurieren |

## Referenz

| Befehl | Was er beantwortet |
|---|---|
| `v fmt` | Ist der Quellcode formatiert? (`-w`, `-diff`, `-l`, `-verify`, `-c`) |
| `v vet` | Sieht etwas verdächtig aus? (`-W`, `-F`, `-I`, `-r`, `-p`) |
| `v test` | Laufen die Tests durch? (`-run-only`, `-stats`, `VTEST_ONLY`) |
| `v doc` | Was dokumentiert dieses Modul? (`-all`, `-f`, `-o`, `-os cross`) |
| `v ast` | Welche Form hat diese Datei? (`-p` für JSON auf stdout) |
| `v where` | Wo ist dieses Symbol deklariert? (`-mod`, `-dir`, `-vis`) |
| `v mod why` | Was importiert dieses Modul? |
| `v reduce` | Was ist der kleinste Quellcode, der noch scheitert? |
| `v cover` | Was hat der Testlauf ausgeführt? (`-H`, `--uncovered`, `--lcov`) |
| `v missdoc` | Welchen öffentlichen Funktionen fehlt ein Doc-Kommentar? (`-p`, `--verify`) |
| `v check-md` | Kompilieren die V-Blöcke in diesem Markdown? |
| `v bump` | Die Version in `v.mod` vorwärts bewegen (`--patch`, `--minor`, `--major`) |
| `v bin2v` | Diese Dateien als V-Konstanten einbetten |
| `v time`, `v repeat`, `v retry` | Wie lange dauert es, und ist es instabil? |
| `v mcp` | Wie spricht ein Coding-Agent mit diesem Compiler? (`serve`, `tools`, `install`) |
| `v skills` | Welche Agent-Skills liefert dieser Compiler mit? (`list`, `add`, `update`, `remove`, `path`) |
| `v -check` | Kompiliert der V-Code noch? |
| `v -json-errors`, `v -agent-errors` | Kann ein Werkzeug die Diagnosen als JSON lesen? (die Agentenform impliziert die JSON-Form) |
| `v -color`, `v -nocolor` | Sollen Diagnosen ANSI-Farben behalten? |
| `v -profile` | Wo verbringt das Programm seine Zeit? |
| `v doctor`, `v env` | Was tut diese Installation? |
| `v up`, `v clean` | Den Compiler aktualisieren, Build-Reste entfernen |
| `v install`, `v list`, `v outdated`, `v update`, `v upgrade`, `v remove` | Paketverwaltung |
| `v link`, `v unlink` | Einen lokalen Checkout als installiertes Modul verwenden |
| `v tool` | Ein Werkzeugmodul nach Namen ausführen |

## Übungen

1. Führen Sie `v fmt -l .` in einem Projekt aus, formatieren Sie eine gelistete Datei mit `-w` und bestätigen Sie, dass sie aus der Liste verschwindet.
2. Fügen Sie zwei `test_`-Funktionen hinzu, lassen Sie eine scheitern und führen Sie nur die andere mit `-run-only` aus.
3. Kompilieren Sie ein winziges Programm mit `-profile profile.txt`, sortieren Sie dann den Bericht nach exklusiver Zeit und nennen Sie die langsamste Funktion.

## Weiter

[Chapter 18: Cross-Compilation and Deployment](ch18-cross-compilation-and-deployment.md)
