# Capitolo 11: Testing

Il framework di test di V è integrato: un file `_test.v`, funzioni che iniziano con
`test_`, e un comando. Non c'è un test runner da installare, nessuna libreria di
asserzioni da scegliere, e nessun test double da cablare.

## In questo capitolo

- [Scrivere un test](ch11-01-writing-a-test.md)
- [File di test ed esecuzione](ch11-02-test-files-and-running-tests.md)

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
