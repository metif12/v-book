# Capitolo 13: Funzionalità Funzionali

V non è un linguaggio funzionale, ma prende in prestito le parti che rendono il codice
più corto: le funzioni sono valori, possono essere passate ad altre funzioni, e
possono portare con sé variabili dallo scope in cui sono state scritte.

## Le funzioni sono valori

Un tipo funzione si scrive come la sua firma - `fn (int) int` è "una funzione
che prende un `int` e restituisce un `int`":

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## Funzioni anonime

Un letterale di funzione non ha nome:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```

## Le closure catturano copie

Una closure è una funzione che usa variabili dall'esterno. V richiede che siano
elencate tra parentesi quadre dopo `fn`:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

La cattura è una **copia**. `inc` possiede il proprio `count` e lo incrementa, ecco
perché stampa 1 e 2 - mentre `count` in `main` è ancora 0. La cattura non
condivide lo stato all'indietro.

Una closure che viene restituita tiene viva la sua copia catturata:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```

## Metodi degli array

Gli array accettano funzioni, il che copre la maggior parte di ciò che altrimenti scriveresti come ciclo:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    doubled := nums.map(fn (x int) int {
        return x * 2
    })
    println(doubled)
    evens := nums.filter(fn (x int) bool {
        return x % 2 == 0
    })
    println(evens)
    println(nums.any(fn (x int) bool {
        return x > 4
    }))
    println(nums.all(fn (x int) bool {
        return x > 0
    }))
}
```
```output
[2, 4, 6, 8, 10]
[2, 4]
true
true
```

## Ordinare con un comparatore

`sort()` ordina elementi comparabili; `sort_with_compare` ti lascia decidere. Il comparatore riceve puntatori e restituisce negativo, zero o positivo:

```v
fn main() {
    mut nums := [3, 1, 2]
    nums.sort()
    println(nums)
    nums.sort_with_compare(fn (a &int, b &int) int {
        return *b - *a
    })
    println(nums)
}
```
```output
[1, 2, 3]
[3, 2, 1]
```

## Approfondimento

- Non c'è `reduce` sugli array - usa un ciclo o un tuo helper.
- La lista di cattura è obbligatoria: usare una variabile esterna senza elencarla è un errore di compilazione.
- Le catture sono copie, quindi per condividere stato cattura qualcosa di simile a un riferimento (un array o una mappa) o usa una struct con metodi.
- I tipi funzione funzionano come parametri, campi di struct e tipi di ritorno - è così che si costruiscono i callback.
- I valori catturati di una closure vivono quanto la closure stessa, anche dopo che la funzione che l'ha creata è ritornata.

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

[Capitolo 14: Concorrenza](ch14-concurrency.md)
