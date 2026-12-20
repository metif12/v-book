# Alltagsbefehle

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

## v vet

Meldet verdächtige Codekonstrukte. Es geht um Korrektheit und Form, nicht um Kompilierung, führen Sie es also vor `v test` aus:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

Es meldet auch Stilsünden wie Einrückung mit Leerzeichen, was es zu einem billigen zweiten Augenpaar für eine Datei macht, die noch nicht durch `v fmt` gelaufen ist.

## v test

Führt die `_test.v`-Dateien eines Verzeichnisses oder einer Datei aus:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_`-Funktionen werden automatisch aufgerufen, und `assert` darin protokolliert den Fehlschlag mit seiner Position.

### Einen bestimmten Test ausführen

`-run-only` nimmt ein Glob-Muster, und nur die passenden `test_`-Funktionen laufen. Eine Datei ohne passende Funktion wird übersprungen:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

Globs unterstützen `*` und `?` - sie sind keine regulären Ausdrücke. Ein Tippfehler im Muster trifft nichts, und V meldet trotzdem Erfolg, prüfen Sie also die Gesamtzahl.

### Weitere Testoptionen

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### Aktuell bleiben: v up und v clean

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

## v doc

Erzeugt die Dokumentation eines Moduls aus seinen Doc-Kommentaren. Ein Modul wird benannt, nicht adressiert:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rendert die Dokumentation aller Standardbibliotheksmodule auf einmal. `-all` schließt private Deklarationen ein, `-os cross` dokumentiert die Symbole jeder Plattform, und `-check-examples` kompiliert die Beispiele in den Doc-Kommentaren, ohne sie auszuführen.
## Code durch den Compiler lesen

Drei Befehle beantworten Fragen über eine Codebasis, ohne jede Datei zu lesen:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` ohne `-p` schreibt `site/main.json`, statt auszugeben. `v where` nimmt eine Art (`fn`, `struct`, `method`, `enum`, `const`, ...) und einen Namen und durchsucht auch vlib, sofern `-mod main` es auf das Projekt beschränkt. `v mod why` gibt ein Modul pro Zeile aus, vom Projekt bis zu dem, nach dem Sie gefragt haben; für ein Modul, das niemand importiert, sagt es das, und das ist der Fall, bei dem sich Handeln lohnt.

## Projekt-Hygiene

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` endet mit Nicht-Null, wenn Dokumentation fehlt, das ist die CI-Form. `v check-md` kompiliert die V-Beispiele in einer Markdown-Datei - dieselbe Idee wie das eigene `tools/code_check.vsh` dieses Buchs - und meldet Blöcke, die kaputt oder unformatiert sind. `v bump` findet die erste versionartige Zeile in `v.mod` (oder in den Dateien, die Sie nennen) und erhöht sie.

## Dateien einbetten

`v bin2v` verwandelt beliebige Dateien in V-Konstanten, sodass ein Programm seine Bilder und Fonts mitführen kann, statt sie von der Platte zu lesen:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

Die erzeugte Datei enthält `logo_png` und `logo_png_len` (private Konstanten, erzeugen Sie sie also in dem Modul, das sie verwendet). Ohne `-w` geht der Quellcode auf stdout. Für eine einzelne Datei macht `$embed_file('logo.png')` dasselbe zur Kompilierzeit.

## Einen Build prüfen

`-check` ist ein Build-Flag: Es scannt, parst und prüft jede Funktion, ohne eine Binary zu erzeugen.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

Es ist die schnelle Antwort auf „kompiliert das noch", und es ist, was ein Editor beim Speichern ausführt. Es fängt keine Fehler, die erst beim C-Kompilieren oder Linken auftreten - dafür brauchen Sie einen echten Build.

## Cross-Compilation

V kann Code für andere Betriebssysteme und Architekturen von einer Maschine aus kompilieren:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[Cross-Compilation und Deployment](ch18-cross-compilation-and-deployment.md) behandelt Produktions-Builds und die Release-Pipeline.

