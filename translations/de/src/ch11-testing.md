# Kapitel 11: Testen

Vs Test-Framework ist eingebaut: eine `_test.v`-Datei, Funktionen, die mit `test_` beginnen, und ein Befehl. Es gibt keinen Test-Runner zu installieren, keine Assertion-Bibliothek auszuwählen und keine Test-Doubles zu verdrahten.

## Die Form eines Tests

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

## Testdateien im Detail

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

## Tiefer gehen

**Asserts können weiterlaufen.** Beim Prototyping verdeckt ein abbrechendes assert alles nach dem ersten Fehlschlag. Markieren Sie die Funktion mit `@[assert_continues]`, und jedes fehlschlagende assert gibt aus und die Funktion macht weiter:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

Ein fehlschlagender Lauf meldet jedes assert, statt beim ersten zu stoppen:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

Das Attribut funktioniert auch in Testfunktionen: Ein fehlschlagender Test damit meldet jedes fehlgeschlagene assert, nicht nur das erste.

**Asserts verschwinden aus Produktions-Builds.** Jedes `assert` wird entfernt, wenn das Programm mit `-prod` kompiliert wird. Asserts dokumentieren während der Entwicklung eine Invariante; sie sind keine Validierungsschicht. Ein Programm, das sich auf ein assert verlässt, um schlechte Eingabe abzulehnen, hat in der Produktion keine solche Prüfung.

**`-stats` zählt Assertions pro Test.** Die Anzahl im Bericht ist die Zahl der Asserts, die in dieser Funktion liefen, ein schneller Weg, einen Test zu erkennen, der früh zurückkehrt.

## Häufige Fehler

| Fehler | Was passiert | Lösung |
|---|---|---|
| Datei nicht `_test.v` benannt | `v test` ignoriert sie | In `name_test.v` umbenennen |
| Funktion nicht `test_` benannt | Sie wird nicht ausgeführt | Mit `test_` beginnen |
| `v -assert continues` | Unbekannte Option | `@[assert_continues]` verwenden |
| In der Produktion auf ein assert verlassen | `-prod` entfernt es | Explizit validieren |
| Ein Test gibt versehentlich einen Fehler zurück | Der Test scheitert mit „failed propagation" | Ihn behandeln oder darauf assertieren |
| Ein assert ohne Meldung | Der Bericht zeigt nur den Ausdruck | `, 'context ${x}'` ergänzen |

## Referenz

| Form | Bedeutung |
|---|---|
| `_test.v` | Das Suffix, das eine Testdatei markiert |
| `fn test_name()` | Eine Testfunktion |
| `assert cond, 'message'` | Prüfen, bei Fehlschlag abbrechen |
| `@[assert_continues]` | Jeden Fehlschlag melden und weitermachen |
| `testsuite_begin` / `testsuite_end` | Vor/nach der Suite ausführen |
| `testdata/` | Fixture-Ordner, den der Runner ignoriert |
| `@VEXE` | Pfad zum V-Compiler |
| `v test .` | Alle Tests unter einem Verzeichnis ausführen |
| `v test file_test.v` | Eine Testdatei ausführen |
| `v -stats test .` | Zeit pro Test und Assertion-Anzahlen |
| `v test . -run-only PAT` | Nur passende Tests ausführen |
| `-prod` | Entfernt alle Asserts |

## Übungen

1. Schreiben Sie eine `_test.v`-Datei für eine Funktion, die Sie früher geschrieben haben, mit einem Test für den Erfolgspfad und einem für den Fehlerpfad.
2. Markieren Sie eine Testfunktion mit `@[assert_continues]`, geben Sie ihr drei Asserts, die alle fehlschlagen, und lesen Sie den ganzen Bericht.
3. Fügen Sie einen `testdata/`-Ordner mit einer Fixture-Datei hinzu und lesen Sie sie aus einem Test.
