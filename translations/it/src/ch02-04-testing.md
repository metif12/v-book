# Test con v test

I test sono documentazione eseguibile: mostrano cosa il codice dovrebbe fare e falliscono quando smette di farlo. V include un test runner, quindi non c'è nulla da installare.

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

## Approfondimento

- I test girano in parallelo per impostazione predefinita, quindi non devono dipendere dall'ordine reciproco o da file condivisi.
- Un test che restituisce `!` o `?` può propagare gli errori invece di asserirli.
- Il capitolo completo - copertura, benchmark, attributi di assert, struttura del progetto - è [Capitolo 11: Testing](ch11-testing.md).

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Funzione chiamata `add_test()` | Mai scoperta come test | Chiamala `test_add()` |
| File chiamato `tests.v` | Non viene raccolto | Rinominalo `tests_test.v` |
| Funzione di test con parametri | Non viene eseguita | Non accettare argomenti |
| Asserire `assert x = 1` | Assegnazione, non confronto | Usa `==` |

## Esercizi

1. Scrivi una `div(a int, b int) int` e un test per essa, incluso cosa succede quando `b` è 0.
2. Rompi di proposito un'asserzione e leggi il resoconto del fallimento.
3. Testa una funzione che restituisce `?int`: asserisci `none` e un valore reale.

## Avanti

[Capitolo 3: Concetti Comuni](ch03-common-concepts.md)
