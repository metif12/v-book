# Einen Test schreiben

Ein Test lebt in einer Datei, deren Name auf `_test.v` endet, in einer Funktion, deren Name mit `test_` beginnt:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Führen Sie die Datei oder das Verzeichnis aus:

```bash
v math_test.v
v test .
```

Eine `_test.v`-Datei wird als eigenes Programm kompiliert, sie beeinflusst den normalen Build also überhaupt nicht. `v test .` läuft den Verzeichnisbaum ab und führt jede `_test.v`-Datei darunter aus.

## Was ein assert ausgibt

Ein `assert` prüft, dass sein Ausdruck wahr ist, und wenn er fehlschlägt, bricht das Programm ab. Die Werte auf beiden Seiten eines Vergleichs werden ausgegeben, sodass ein unerwarteter Wert sich selbst benennt:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

Das gelingt. Ein fehlschlagendes assert meldet den Ausdruck, beide Werte und Ihre Meldung. Für `assert i < 1, 'assertion failed for i: ${i}'` mit `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Die Meldung ist ein beliebiger String-Ausdruck, sie kann also die Schleifenvariable interpolieren.

## Ihr erster Test

Ein Test liegt in einer Datei, deren Name auf `_test.v` endet, neben dem Code, den er testet, und jeder Test ist eine Funktion, deren Name mit `test_` beginnt:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Führen Sie ihn vom Projektwurzelverzeichnis aus aus:

```bash
v test .
```


## Tests ausführen

| Befehl | Führt aus |
|---|---|
| `v test .` | Jede `_test.v`-Datei unter dem aktuellen Verzeichnis |
| `v test path/` | Jeden Test in diesem Verzeichnisbaum |
| `v path/add_test.v` | Eine einzelne Testdatei direkt (so reproduzieren Sie einen einzelnen Fehler) |


## Einen Fehlschlag lesen

Wenn eine Assertion fehlschlägt, zeigt V die Datei, die Zeile, die Funktion, den Ausdruck und beide Seiten:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

Der linke Wert ist, was der Ausdruck erzeugt hat (`0`); der rechte ist, was der Test erwartet hat (`1`). Die Korrektur ist entweder der Code oder die Erwartung - hier war der Test falsch: `-1 + 1` ist `0`.


## Ein erfolgreicher Lauf

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

Die Zeiten ändern sich bei jedem Lauf; die Zusammenfassungszeile - `1 passed, 1 total` - ist, worauf es ankommt.


## Wie Tests gefunden werden

- Die Datei muss auf `_test.v` enden.
- Die Funktion muss mit `test_` beginnen und keine Argumente annehmen.
- Testdateien gehören zum selben Modul wie der Code daneben, daher sind Hilfsfunktionen direkt aufrufbar, ohne Importe.


## Assertions

`assert` ist das Herz eines Tests: Es prüft einen Ausdruck und bricht den Test mit einem Bericht ab, wenn er falsch ist.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Alles, was `bool` ist, lässt sich assertieren: Vergleiche, Enthaltensein (`x in arr`), `is`-Typprüfungen, Aufrufe von Funktionen, die `bool` zurückgeben.

