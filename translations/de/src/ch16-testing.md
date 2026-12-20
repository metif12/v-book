# Kapitel 16: Testen

Vs Test-Framework ist eingebaut: eine `_test.v`-Datei, Funktionen, die mit `test_` beginnen, und ein Befehl. Es gibt keinen Test-Runner zu installieren, keine Assertion-Bibliothek auszuwählen und keine Test-Doubles zu verdrahten.

## In diesem Kapitel

- [Einen Test schreiben](ch16-01-writing-a-test.md)
- [Testdateien und Tests ausführen](ch16-02-test-files-and-running-tests.md)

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
