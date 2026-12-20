# Testdateien und Tests ausführen

Eine Testdatei deklariert üblicherweise dasselbe Modul wie der Code, den sie testet, damit sie private Funktionen aufrufen kann:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Zwei Funktionen laufen um die gesamte Suite herum: `testsuite_begin` vor dem ersten Test und `testsuite_end` nach dem letzten - der Ort, um ein gemeinsames Fixture zu öffnen und wieder zu schließen.

Eine Testfunktion darf einen Fehler zurückgeben. Wenn der Fehler aus der Funktion weiterreicht, scheitert der Test, was es möglich macht, den Fehlerpfad zu testen, ohne auf den Typ des Fehlers zu assertieren:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Ein Ordner namens `testdata` neben Ihren `_test.v`-Dateien wird vom Test-Runner ignoriert, er kann also Fixtures halten: Textdateien zum Parsen, absichtlich kaputte V-Quellen und alles andere, was ein Test lesen muss. `@VEXE` hält den Pfad zum Compiler, sodass ein Test die Toolchain finden kann, unter der er läuft:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Eine Teilmenge ausführen

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` nimmt eine kommagetrennte Liste von Glob-Mustern. Ohne Platzhalter trifft ein Muster einen Testnamen exakt; `test_add*` trifft `test_add` und `test_add_negative`. Eine `_test.v`-Datei ohne passende Funktion wird ganz übersprungen.

`-stats` meldet jeden Test nach Namen, seine Zeit und wie viele Assertions er ausgeführt hat:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```
