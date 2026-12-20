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

## Il tuo primo test

Un test vive in un file il cui nome termina con `_test.v`, accanto al codice che testa, e ogni test è una funzione il cui nome inizia con `test_`:

```v
fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

Eseguilo dalla radice del progetto:

```bash
v test .
```


## Eseguire i test

| Comando | Esegue |
|---|---|
| `v test .` | Ogni file `_test.v` sotto la directory corrente |
| `v test path/` | Ogni test in quell'albero di directory |
| `v path/add_test.v` | Un singolo file di test direttamente (come riproduci un singolo fallimento) |


## Leggere un fallimento

Quando un'asserzione fallisce, V mostra il file, la riga, la funzione,
l'espressione e entrambi i lati:

```text
FAIL  [2/2] ... add_test.v
add_test.v:7: fn test_add
   > assert add(-1, 1) == 1
     Left value (len: 1): `0`
    Right value (len: 1): `1`
```

Il valore sinistro è ciò che l'espressione ha prodotto (`0`); il destro è ciò che il
test si aspettava (`1`). La correzione è o il codice o l'aspettativa - qui il
test era sbagliato: `-1 + 1` è `0`.


## Un'esecuzione riuscita

```text
---- Testing... ----------------------------------------------------------------
OK      76.210 ms .../add_test.v
--------------------------------------------------------------------------------
Summary for all V _test.v files: 1 passed, 1 total. Elapsed time: 794 ms, on 1 job.
```

I tempi cambiano a ogni esecuzione; la riga di riepilogo - `1 passed, 1 total` - è ciò che conta.


## Come vengono trovati i test

- Il file deve terminare con `_test.v`.
- La funzione deve iniziare con `test_` e non accettare argomenti.
- I file di test appartengono allo stesso modulo del codice accanto, quindi le funzioni di supporto sono chiamabili direttamente, senza importazioni.


## Asserzioni

`assert` è il cuore di un test: controlla un'espressione e interrompe il test
con un resoconto quando è falsa.

```v
fn test_strings() {
    s := 'V book'
    assert s.contains('book')
    assert s.len == 6
}
```

Qualsiasi cosa sia `bool` si può asserire: confronti, appartenenza (`x in arr`), controlli di tipo `is`, chiamate a funzioni che restituiscono `bool`.

