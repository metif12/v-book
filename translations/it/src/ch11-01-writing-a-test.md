# Scrivere un test

Un test vive in un file il cui nome termina in `_test.v`, in una funzione il cui nome
inizia con `test_`:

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

Esegui il file, o la directory:

```bash
v math_test.v
v test .
```

Un file `_test.v` viene compilato come programma a sé, quindi non influenza per nulla la
build normale. `v test .` percorre l'albero di directory ed esegue ogni
file `_test.v` sotto di esso.

## Cosa stampa un assert

Un `assert` controlla che la sua espressione sia vera, e quando fallisce il programma
si interrompe. I valori su ciascun lato di un confronto vengono stampati, quindi un valore
inatteso si nomina da solo:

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

Passa. Un assert fallito riporta l'espressione, entrambi i valori e il tuo
messaggio. Per `assert i < 1, 'assertion failed for i: ${i}'` con `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

Il messaggio è una qualsiasi espressione stringa, quindi può interpolare la variabile del ciclo.
