# Capitolo 11: Testing

Il framework di test di V è integrato: un file `_test.v`, funzioni che iniziano con
`test_`, e un comando. Non c'è un test runner da installare, nessuna libreria di
asserzioni da scegliere, e nessun test double da cablare.

## La forma di un test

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

## I file di test in dettaglio

Un file di test di solito dichiara lo stesso modulo del codice che testa, così può
chiamare funzioni private:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

Due funzioni girano attorno all'intera suite: `testsuite_begin` prima del primo
test e `testsuite_end` dopo l'ultimo - il posto per aprire un fixture condiviso
e richiuderlo.

Una funzione di test può restituire un errore. Se l'errore si propaga fuori dalla
funzione, il test fallisce, il che rende possibile testare il percorso di fallimento
senza asserire sul tipo dell'errore:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

Una cartella chiamata `testdata` accanto ai tuoi file `_test.v` è ignorata dal test
runner, quindi può contenere fixture: file di testo da parsare, sorgenti V
deliberatamente rotti, e qualsiasi altra cosa un test debba leggere. `@VEXE` contiene il
percorso del compilatore, così un test può localizzare la toolchain sotto cui gira:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## Eseguire un sottoinsieme

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` accetta una lista separata da virgole di pattern glob. Senza wildcard
un pattern corrisponde esattamente a un nome di test; `test_add*` corrisponde a `test_add` e
`test_add_negative`. Un file `_test.v` senza funzione corrispondente viene saltato
del tutto.

`-stats` riporta ogni test per nome, il suo tempo, e quante asserzioni ha fatto:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## Approfondimento

**Gli assert possono continuare.** Mentre prototipi, un assert che si interrompe nasconde
tutto dopo il primo fallimento. Tagga la funzione con
`@[assert_continues]` e ogni assert fallito stampa e la funzione
prosegue:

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

Un'esecuzione fallita riporta ogni assert invece di fermarsi al primo:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

L'attributo funziona anche nelle funzioni di test: un test fallito con esso riporta
ogni assert fallito, non solo il primo.

**Gli assert spariscono dalle build di produzione.** Ogni `assert` viene rimosso quando
il programma è compilato con `-prod`. Gli assert documentano un invariante durante
lo sviluppo; non sono un livello di validazione. Un programma che conta su un
assert per rifiutare input sbagliato non ha tale controllo in produzione.

**`-stats` conta le asserzioni per test.** Il conteggio nel report è il numero
di assert eseguiti in quella funzione, un modo rapido di notare un test che
ritorna presto.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| File non chiamato `_test.v` | `v test` lo ignora | Rinominalo `name_test.v` |
| Funzione non chiamata `test_` | Non viene eseguita | Prefissala con `test_` |
| `v -assert continues` | Opzione sconosciuta | Usa `@[assert_continues]` |
| Contare su un assert in produzione | `-prod` lo rimuove | Valida esplicitamente |
| Un test che restituisce un errore per caso | Il test fallisce con "failed propagation" | Gestiscilo, o asserisci su di esso |
| Un assert senza messaggio | Il report mostra solo l'espressione | Aggiungi `, 'context ${x}'` |

## Riferimento

| Forma | Significato |
|---|---|
| `_test.v` | Il suffisso che marca un file di test |
| `fn test_name()` | Una funzione di test |
| `assert cond, 'message'` | Controlla, interrompe al fallimento |
| `@[assert_continues]` | Riporta ogni fallimento e continua |
| `testsuite_begin` / `testsuite_end` | Eseguite prima/dopo la suite |
| `testdata/` | Cartella fixture ignorata dal runner |
| `@VEXE` | Percorso del compilatore V |
| `v test .` | Esegue ogni test sotto una directory |
| `v test file_test.v` | Esegue un file di test |
| `v -stats test .` | Tempi e conteggi di asserzioni per test |
| `v test . -run-only PAT` | Esegue solo i test corrispondenti |
| `-prod` | Rimuove tutti gli assert |

## Esercizi

1. Scrivi un file `_test.v` per una funzione che hai scritto prima, con un test per
   il percorso di successo e uno per il percorso di fallimento.
2. Tagga una funzione di test con `@[assert_continues]`, dalle tre assert che falliscono
   tutte, e leggi tutto il report.
3. Aggiungi una cartella `testdata/` con un file fixture, e leggilo da un test.
