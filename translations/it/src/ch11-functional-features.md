# Capitolo 11: Funzionalità Funzionali

V non è un linguaggio funzionale, ma prende in prestito le parti che rendono il codice
più corto: le funzioni sono valori, possono essere passate ad altre funzioni, e
possono portare con sé variabili dallo scope in cui sono state scritte.

## In questo capitolo

- [Funzioni come valori](ch11-01-functions-as-values.md)
- [Closure](ch11-02-closures.md)
- [Metodi degli array e ordinamento](ch11-03-array-methods-and-sorting.md)
- [Tipi di funzione](ch11-04-function-types.md)
- [Funzioni e Closure](ch11-05-by-example-functions-and-closures.md)

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Usare una variabile esterna senza elencarla | Errore di compilazione: must be explicitly listed as inherited variable | Scrivi `fn [x] () { ... }` |
| Aspettarsi che una cattura riscriva | La variabile esterna è invariata | Restituisci il valore, o cattura un contenitore condiviso |
| Chiamare `nums.reduce(...)` | Funzione sconosciuta | Usa un ciclo |
| Il comparatore prende `int` invece di `&int` | Tipo non corrispondente | Usa `fn (a &int, b &int) int` |

## Riferimento

| Forma | Significato |
|---|---|
| `fn (int) int` | Un tipo funzione |
| `fn (x int) int { ... }` | Una funzione anonima |
| `fn [x, mut y] () { ... }` | Una closure con catture |
| `arr.map(fn (x T) U { ... })` | Trasforma ogni elemento |
| `arr.filter(fn (x T) bool { ... })` | Tieni gli elementi corrispondenti |
| `arr.any(...)` / `arr.all(...)` | Uno / tutti corrispondono |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Ordinamento personalizzato |

## Esercizi

1. Scrivi `fn apply_all(xs []int, f fn (int) int) []int` che mappa `f` sull'array.
2. Costruisci una closure contatore e spiega perché la variabile esterna non cambia.
3. Ordina un array di stringhe per lunghezza con `sort_with_compare`.

## Avanti

[Capitolo 12: Funzionalità Avanzate](ch12-advanced-features.md)
