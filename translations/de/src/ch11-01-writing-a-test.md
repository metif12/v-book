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
