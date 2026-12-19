# Everyday Commands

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

## v doc

Erzeugt die Dokumentation eines Moduls aus seinen Doc-Kommentaren. Ein Modul wird benannt, nicht adressiert:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` rendert die Dokumentation aller Standardbibliotheksmodule auf einmal. `-all` schließt private Deklarationen ein, `-os cross` dokumentiert die Symbole jeder Plattform, und `-check-examples` kompiliert die Beispiele in den Doc-Kommentaren, ohne sie auszuführen.
