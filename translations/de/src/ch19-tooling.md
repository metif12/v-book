# Kapitel 19: Werkzeuge

Der Befehl `v` ist eine Toolchain, nicht nur ein Compiler. Dieses Kapitel behandelt die Befehle, nach denen Sie tatsächlich greifen werden, was jeder tut und was er ausgibt.

## Die Grundlagen

### v fmt

Formatiert V-Quellcode. `v fmt` schreibt den formatierten Quellcode auf die Standardausgabe, `-w` ist also das, was die Datei ändert:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` und `-c` prüfen beide, `-c` ist das schnellere von beiden und `-verify` das genauere. `-w` ist, was Sie beim Speichern wollen. Um einen Codeblock exakt so zu belassen, wie er geschrieben ist, hüllen Sie ihn in `// vfmt off` und `// vfmt on`.

Standardmäßig migriert `v fmt` auch das entfernte `json`-Modul nach `json2`; übergeben Sie `-no-migrate-json2`, um Importe in Ruhe zu lassen.

### v vet

Meldet verdächtige Codekonstrukte. Es geht um Korrektheit und Form, nicht um Kompilierung, führen Sie es also vor `v test` aus:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Es meldet auch Stilsünden wie Einrückung mit Leerzeichen, was es zu einem billigen zweiten Augenpaar für eine Datei macht, die noch nicht durch `v fmt` gelaufen ist.

### v test

Führt die `_test.v`-Dateien eines Verzeichnisses oder einer Datei aus:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_`-Funktionen werden automatisch aufgerufen, und `assert` darin protokolliert den Fehlschlag mit seiner Position.

#### Einen bestimmten Test ausführen

`-run-only` nimmt ein Glob-Muster, und nur die passenden `test_`-Funktionen laufen. Eine Datei ohne passende Funktion wird übersprungen:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Globs unterstützen `*` und `?` - sie sind keine regulären Ausdrücke. Ein Tippfehler im Muster trifft nichts, und V meldet trotzdem Erfolg, prüfen Sie also die Gesamtzahl.

#### Weitere Testoptionen

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

Erzeugt die Dokumentation eines Moduls aus seinen Doc-Kommentaren. Ein Modul wird benannt, nicht adressiert:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rendert die Dokumentation aller Standardbibliotheksmodule auf einmal. `-all` schließt private Deklarationen ein, `-os cross` dokumentiert die Symbole jeder Plattform, und `-check-examples` kompiliert die Beispiele in den Doc-Kommentaren, ohne sie auszuführen.

## Tiefer gehen

### Code durch den Compiler lesen

Drei Befehle beantworten Fragen über eine Codebasis, ohne jede Datei zu lesen:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` ohne `-p` schreibt `site/main.json`, statt auszugeben. `v where` nimmt eine Art (`fn`, `struct`, `method`, `enum`, `const`, ...) und einen Namen und durchsucht auch vlib, sofern `-mod main` es auf das Projekt beschränkt. `v mod why` gibt ein Modul pro Zeile aus, vom Projekt bis zu dem, nach dem Sie gefragt haben; für ein Modul, das niemand importiert, sagt es das, und das ist der Fall, bei dem sich Handeln lohnt.

### Coverage

Coverage ist ein zweistufiger Prozess: mit `-coverage` kompilieren, ausführen, dann die Zähler lesen.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

Löschen Sie das Coverage-Verzeichnis zwischen Läufen: Die Zähler werden angehängt, ein veraltetes meldet also Coverage, die es nicht mehr gibt. `-no-skip-unused` ist manchmal nötig, damit Funktionen, die nur über Reflexion erreichbar sind, einkompiliert und gezählt werden.

### Einen Compilerfehler verkleinern

`v reduce` minimiert ein fehlschlagendes Programm auf den kleinsten Quellcode, der den Fehler noch reproduziert:

```bash
v reduce -m 'unknown function' bad.v
```

Ohne `-m` sucht es nur nach einem C-Kompilierfehler, ein Checker-Fehler braucht also seinen Text. Das Ergebnis landet in `rpdc_<file>.v` im aktuellen Ordner. Kombinieren Sie es mit `v bug`, das ein vorausgefülltes Issue auf GitHub öffnet, damit der Bericht einen minimalen Reproduzierer trägt statt der Datei, an der Sie gerade zufällig gearbeitet haben.

### Projekt-Hygiene

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` endet mit Nicht-Null, wenn Dokumentation fehlt, das ist die CI-Form. `v check-md` kompiliert die V-Beispiele in einer Markdown-Datei - dieselbe Idee wie das eigene `tools/code_check.vsh` dieses Buchs - und meldet Blöcke, die kaputt oder unformatiert sind. `v bump` findet die erste versionartige Zeile in `v.mod` (oder in den Dateien, die Sie nennen) und erhöht sie.

### Dateien einbetten

`v bin2v` verwandelt beliebige Dateien in V-Konstanten, sodass ein Programm seine Bilder und Fonts mitführen kann, statt sie von der Platte zu lesen:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Die erzeugte Datei enthält `logo_png` und `logo_png_len` (private Konstanten, erzeugen Sie sie also in dem Modul, das sie verwendet). Ohne `-w` geht der Quellcode auf stdout. Für eine einzelne Datei macht `$embed_file('logo.png')` dasselbe zur Kompilierzeit.

### Zeitmessen und Wiederholen

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` ist die Antwort, wenn Sie sich fragen, welcher von zwei Befehlen tatsächlich billiger ist. `v repeat` führt einen Befehl mehrmals aus und meldet Mittelwert und Streuung, mit `-w` Aufwärmläufen, `-s` Serien und `-m`/`-f` Regressionsgrenzen für CI. `v retry` ist für instabile Netzaufrufe oder einen belegten Port; `-r` und `-t` ändern seine Grenzen, und `--` vor dem Befehl hält dessen eigene Flags aus Vs Parser heraus.

### Mit Coding-Agenten sprechen: v mcp

V bringt einen Model-Context-Protocol-(MCP-)Server mit, der den Compiler selbst
als Werkzeuge anbietet. MCP ist das Protokoll, das Coding-Agenten und Editoren
sprechen; der Server ist, wie ein Agent V eine Frage stellt, statt zu raten.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

Die Werkzeuge beantworten Fragen, die nur der Compiler beantworten kann: welches
Projekt das ist (`v_project_info`), was eine Datei deklariert (`v_symbols`), was
an einer Position steht (`v_symbol_at`), wo ein Symbol verwendet wird
(`v_references`), eine stdlib-Signatur (`v_stdlib_doc`), ob Code typcheckt
(`v_check`), ob die Tests durchlaufen (`v_test_run`), die Routen einer
veb-App (`v_veb_routes`), plus Werkzeuge für Formatierer, Umbenennen und
abgesicherte Bearbeitung (`v_format`, `v_rename_symbol`, `v_edit_replace`).
Parser und Formatierer laufen im selben Prozess, sie antworten also korrekt zu
Code, der noch nicht kompiliert; `v_check` führt den Compiler aus, seine Antwort
ist also die, die ein Build geben würde.

Registrieren Sie den Server bei einem Client, statt dessen JSON von Hand zu
bearbeiten:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

Die Clients, die es kennt:

| Client | Benutzerdatei | Projektdatei | Schlüssel |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | Zed's `settings.json` | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

Ein opencode-Eintrag, wie `v mcp install` ihn schreibt, sieht so aus:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

Die anderen Clients nehmen einen `command`-String plus ein `args`-Array statt
eines `command`-Arrays. Der Eintrag benennt den Compiler, der den Installer
ausgeführt hat, mit vollem Pfad, sodass er weiter funktioniert, wenn sich `PATH`
ändert. Der Installer bearbeitet die Datei textuell: Kommentare um den Eintrag
überleben, andere Einstellungen bleiben unangetastet, und ungültiges JSON wird
gemeldet statt überschrieben. Er schreibt kein Token und keine Zugangsdaten -
es gibt nichts zu authentifizieren.

Eine nützliche Schleife, sobald der Server verbunden ist:

1. `v_project_info` einmal, um Modul, Compiler und Wurzel zu erfahren.
2. `v_symbols` vor dem Lesen einer Datei; es trägt die Doc-Kommentare.
3. `v_check` nach jeder Änderung; es liefert Datei, Zeile und Spalte.
4. `v_test_run` für das Verhalten - `v_check` kann ein falsches Ergebnis nicht
   fangen.

Der Server veröffentlicht außerdem Ressourcen: Jeder installierte Hilfetext ist
als `v://help/<topic>` lesbar, und die gebündelten Skills sind als
`skill://<name>/<path>` lesbar.

### Agent-Skills: v skills

Der Compiler trägt auch Agent-Skills - kurze Anweisungssätze, die ein Agent
lädt, wenn eine Aufgabe zu ihnen passt. Ein Skill ist ein Verzeichnis mit einem
`SKILL.md`-Einstiegspunkt, dem Layout, das Coding-Agenten ohnehin lesen.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

Projekt-Skills liegen in `.agents/skills/<name>/` und globale in
`~/.agents/skills/<name>/`. Installieren Sie nur, was die Arbeit braucht: Ein
Agent kann die Namen und Beschreibungen in seinem Kontext tragen und den
vollständigen Skill bei Bedarf laden. Die Installation hält in `origin.json`
neben den Skill-Verzeichnissen fest, was sie geschrieben hat, so unterscheidet
`update` eine unveränderte alte Kopie (`stale`) von einer lokal bearbeiteten
(`edited or unrecorded`). `--force` überschreibt lokale Änderungen, `--dry-run`
zeigt eine Vorschau, und `v up -skills` frischt die globalen Skills beim
Aktualisieren von V auf.

### Agentenfreundliche Compiler-Ausgabe

Ein Agent, der Compiler-Ausgabe liest, will Struktur, keinen Quelltextauszug.
Drei Flags steuern das:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` gibt jeden Fehler, jede Warnung und jeden Hinweis als ein
JSON-Objekt pro Zeile auf stderr aus, mit `file`, `line`, `col`, `end_line`,
`end_col`, `severity` und `message`. Zeilen und Spalten beginnen bei 1, und
Spalten zählen Bytes.

`-agent-errors` impliziert `-json-errors` und ergänzt `error_code` (einen
stabilen Code wie `E_CHECK_UNDEFINED_VAR`), `context_snippet` (die fehlerhafte
Quellzeile), `explanation`, `suggested_fix`, `doc_url` und `location`. Die Codes
sind in `SKILL.md` im Wurzelverzeichnis des V-Repositories dokumentiert.
`-ai-diagnostics` und `-agent-diagnostics` werden als Aliase akzeptiert.
`v mcp` fordert diese Form für `v_check` und `v_test_run` automatisch an, ein
Agent, der den MCP-Server verwendet, bekommt sie also ohne das Flag.

Für eine Datei mit `x := y + 1`, in der `y` undefiniert ist, gibt
`-agent-errors` dies aus (hier hübsch formatiert; der Compiler gibt es in einer
Zeile aus):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` und `-nocolor` erzwingen die ANSI-Färbung an oder aus; eine Log-Datei
oder eine Pipe will `-nocolor`. `-W` verwandelt Warnungen in Fehler, was ein
CI-Job will. Diagnosen gehen auf stderr, stdout bleibt also sauber für die
eigene Ausgabe des Programms.

### Einen Build prüfen

`-check` ist ein Build-Flag: Es scannt, parst und prüft jede Funktion, ohne eine Binary zu erzeugen.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Es ist die schnelle Antwort auf „kompiliert das noch", und es ist, was ein Editor beim Speichern ausführt. Es fängt keine Fehler, die erst beim C-Kompilieren oder Linken auftreten - dafür brauchen Sie einen echten Build.

### Cross-Compilation

V kann Code für andere Betriebssysteme und Architekturen von einer Maschine aus kompilieren:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation und Deployment](ch21-cross-compilation-and-deployment.md) behandelt Produktions-Builds und die Release-Pipeline.

### Profiling

Profiling ist ein Build-Flag statt eines Befehls. `-profile` instrumentiert das Programm, schreibt beim Beenden ein Profil, und `-prof` ist die kürzere Schreibweise:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

Der Bericht hat fünf Spalten: Aufrufanzahl, Gesamtzeit, exklusive Zeit, Durchschnittszeit und den Funktionsnamen. Die Spalte der exklusiven Zeit zeigt, wo das Programm tatsächlich seine Zeit verbringt, und nach ihr sollten Sie sortieren:

```bash
sort -n -k3 profile.txt | tail
```

Nützliche Begleiter:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

Für eine schnelle Messung reicht oft eine Stoppuhr im Programm - [Performance und Benchmarking](ch22-performance-and-benchmarking.md) hat das Muster.

### Diagnose: v doctor und v env

`v doctor` gibt die Details aus, die ein Bug-Bericht braucht: die Compilerversion, den Git-Zustand, die Umgebung und die gefundene C-Toolchain. Es meldet auch eine `vlib`, die nicht zur `v`-Executable gehört, oder einen Checkout, der nicht am Commit steht, aus dem V gebaut wurde.

```bash
v doctor
```

`v env` gibt die Einstellungen aus, die der Compiler verwendet, eine pro Zeile, mit dem Wert, auf den V zurückfallen würde, wenn eine Variable nicht gesetzt ist - `VEXE`, `VROOT`, `VOS`, `VARCH`, `VMODULES`, `VTMP`. Ein Name allein liefert nur seinen Wert, was eine Shell-Substitution will, und `-json` liefert alle als ein Objekt:

```bash
v env
v env VMODULES
v env -json
```

### Aktuell bleiben: v up und v clean

`v up` aktualisiert den V-Compiler von GitHub, prüft dann das mitgelieferte TinyCC auf Updates und räumt veraltete Caches auf, wenn sich etwas geändert hat:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

Ein Build hinterlässt seine Executable neben den Quellen, nach ihnen benannt. `v clean` entfernt genau diesen Namen und nichts sonst:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

Builds werden standardmäßig pro Modul gecacht: Unveränderte Module verwenden ihre geparsten Deklarationen und nativen Objekte wieder, deshalb ist der zweite Build eines Projekts viel schneller. `-nocache` deaktiviert das für einen Build, und `v wipe-cache` entfernt den Cache, wenn Sie vermuten, dass er veraltet ist. (Das alte Flag `-usecache` ist weg: Caching ist einfach an.)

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

[Kapitel 20: Abschlussprojekt: Webanwendung](ch20-final-project.md)
