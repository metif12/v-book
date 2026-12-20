# Autofree

Autofree è una modalità in cui il compilatore inserisce le chiamate a `free` per te, tracciando
la durata di ogni valore a tempo di compilazione invece di eseguire un garbage collector.

```bash
v -autofree main.v
```

## Come ragiona

Ogni valore sull'heap ha un proprietario. Quando il proprietario esce dallo scope, il compilatore
mette una free alla fine di quello scope. Restituire un valore sposta la proprietà
al chiamante; memorizzarlo in una struct la sposta lì.

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data // ownership moves to the caller
}

fn main() {
    result := build(4)
    println(result)
}
```
```output
[0, 1, 2, 3]
```

## Quanto costa

Il compilatore può liberare solo ciò che riesce a seguire. Il codice che condivide un valore in un
modo che l'analisi non riesce a dimostrare sicuro viene rifiutato invece che perduto, e le
regole sono più severe di quelle di un collector tracing. Ecco perché autofree è una
scelta per ambienti vincolati, non il default.

## Quando usarlo

- Non devi distribuire un collector (target embedded, WASM, codice quasi realtime).
- Vuoi memoria rilasciata in modo deterministico alla fine di uno scope.
- Non per programmi ordinari - il collector è più indulgente
  ([Garbage Collection](ch04-02-garbage-collection.md)).

## Confronto con il collector

| | GC (predefinito) | Autofree |
|---|---|---|
| Chi libera | Il collector a runtime | Il compilatore, staticamente |
| Segue i dati condivisi | Sì | Solo ciò che riesce a dimostrare |
| Pause | Pause di tracing | Nessuna |
| Restrizioni sul tuo codice | Nessuna | Regole più severe |

## Riferimento

| Flag | Effetto |
|---|---|
| `-autofree` | Inserisce le free a fine scope invece di collezionare |

## Esercizi

1. Compila l'esempio con e senza `-autofree` e osserva che entrambi stampano lo stesso risultato.
2. Spiega perché autofree non riesce a seguire un array memorizzato in due posti.

## Autofree

`-autofree` fa inserire al compilatore le chiamate a `free` dove finisce la vita di
un valore, così meno oggetti raggiungono mai il collector:

```v
fn build(n int) []int {
    mut data := []int{}
    for i in 0 .. n {
        data << i
    }
    return data
}

fn main() {
    result := build(4)
    println(result)
}

// v -autofree main.v
```
```output
[0, 1, 2, 3]
```

Il compilatore libera ciò che può dimostrare morto e lascia il resto al GC, quindi
autofree non è un interruttore che elimina il collector - è un complemento. È
ancora marcato work-in-progress; il collector predefinito resta la scelta sicura.
`-manualfree` disattiva le free inserite, per build o per funzione con
`@[manualfree]`.

## Avanti

[Riferimenti](ch04-04-references.md)
