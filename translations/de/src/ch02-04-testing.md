# Testen mit v test

Tests sind ausführbare Dokumentation: Sie zeigen, was der Code tun soll, und schlagen fehl, wenn er es nicht mehr tut. V bringt einen Test-Runner mit, es ist also nichts zu installieren.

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

## Tiefer gehen

- Tests laufen standardmäßig parallel, daher dürfen sie nicht von der Reihenfolge anderer oder von gemeinsamen Dateien abhängen.
- Ein Test, der `!` oder `?` zurückgibt, kann Fehler weiterreichen statt sie zu assertieren.
- Das vollständige Kapitel - Coverage, Benchmarks, Assert-Attribute, Projektlayout - ist [Kapitel 11: Testen](ch11-testing.md).

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Funktion heißt `add_test()` | Wird nie als Test entdeckt | `test_add()` nennen |
| Datei heißt `tests.v` | Wird nicht aufgenommen | In `tests_test.v` umbenennen |
| Testfunktion mit Parametern | Wird nicht ausgeführt | Keine Argumente annehmen |
| `assert x = 1` | Zuweisung, kein Vergleich | `==` verwenden |

## Übungen

1. Schreiben Sie ein `div(a int, b int) int` und einen Test dafür, inklusive dessen, was passiert, wenn `b` 0 ist.
2. Brechen Sie absichtlich eine Assertion und lesen Sie den Fehlerbericht.
3. Testen Sie eine Funktion, die `?int` zurückgibt: assertieren Sie `none` und einen echten Wert.

## Weiter

[Kapitel 3: Häufige Konzepte](ch03-common-concepts.md)
