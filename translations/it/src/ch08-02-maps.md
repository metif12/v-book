# Mappe

Una mappa è una collezione di coppie chiave/valore: ogni chiave appare una volta, e cercare una
chiave è veloce indipendentemente da quante voci la mappa contiene. Il tipo è
`map[K]V`, dove `K` è il tipo delle chiavi e `V` quello dei valori.

Le mappe sono lo strumento giusto quando conti cose, raggruppi cose, o
ricordi qualcosa sotto un nome. Il loro ordine di iterazione è un dettaglio su cui
non dovresti costruire, e quel singolo fatto causa più bug di tutto il resto
insieme.

## Le basi

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

La prima riga crea una mappa vuota. L'assegnazione inserisce o sostituisce, `.len`
conta le voci, e leggere una chiave mai impostata restituisce il valore zero di
`V` - qui `0`. Quest'ultimo comportamento è deliberato: permette di scrivere un contatore
come `m[k]++` senza un controllo prima.

Un letterale riempie una mappa in un'unica espressione:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### La chiave esisteva?

Il valore zero rende una chiave mancante indistinguibile da uno zero memorizzato. Quando
questo conta, testa l'appartenenza con `in`, o leggi con `or`:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` andrebbe in panic - `V panic: map key does not exist` - perché `!`
asserisce che la chiave sia presente. Usa `or` quando l'assenza è normale, e `!` solo quando
l'assenza è un bug di cui vuoi sentire parlare.

### Scrivere

Scrivere richiede `mut`. Assegnare a una chiave esistente sostituisce il suo valore:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Iterare

L'iterazione di una mappa produce una chiave e un valore. Devi dichiarare entrambi - usa `_` per
quello che non ti serve:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` è un errore di compilazione: `declare a key and a value variable when
ranging a map`.

**Non contare sull'ordine di iterazione.** La documentazione di V attualmente descrive l'ordine
di inserimento, ma quella garanzia è esplicitamente passibile di cambiare, quindi non costruire mai
logica su quale chiave viene prima. Quando l'output deve essere stabile, raccogli le chiavi e ordinale:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Cancellare e svuotare

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Valori di qualsiasi tipo

Il valore di una mappa può essere a sua volta una collezione, ed è così che raggruppamento e
conteggio si scrivono di solito:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` su una chiave mancante si legge come un array vuoto, e `<<` poi lo riempie -
la voce viene creata dalla scrittura. Le mappe annidate si comportano allo stesso modo per le scritture:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

Una lettura di una chiave annidata mancante restituisce comunque il valore zero, quindi
`m['missing']['x']` è `0`; solo una scrittura crea la mappa interna.

## Le mappe sono riferimenti

Una variabile mappa punta a dati condivisi, e V 0.5.3 non ti permette di copiare quel
riferimento con un'assegnazione:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Usa `.clone()` per una copia indipendente, o passa la mappa a una funzione:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

Una mappa memorizzata in una struct è condivisa con chiunque legga il campo:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Chiavi

I tipi di chiave supportati includono stringhe, interi, booleani, rune, enum e
float:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

Una struct non è un tipo di chiave supportato:
`map key type 'Key' not supported`. Nella 0.5.3 gli array sono accettati come chiavi, ma
fanno hashing per identità e non per contenuto - memorizzare sotto `[1, 2]` e cercare
un nuovo letterale `[1, 2]` non trova la voce. Usa invece una chiave stringa, intera o
enum.

## Approfondimento

- **L'ordine è un dettaglio su cui non dovresti contare.** Oggi segue l'inserimento,
  ma la documentazione permette che cambi; tratta qualsiasi ordine come un caso.
- **`keys()` e `values()` seguono l'ordine di iterazione della mappa**, su cui non dovresti
  contare; ordinali prima di usarli per l'output.
- **L'uguaglianza confronta i contenuti.** `m == n` è vero quando entrambe le mappe hanno le
  stesse chiavi e valori, inclusi i valori annidati:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Cancellare o inserire mentre si itera** è facile da sbagliare. Raccogli prima le
  chiavi, poi cancella o aggiorna.
- **`for k, mut v in m` modifica i valori sul posto**, comodo per
  normalizzare una mappa:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **La ricerca in una mappa è una ricerca hash.** Il costo medio non cresce con il
  numero di voci, ecco perché le mappe battono scansionare un array per l'appartenenza.

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` o `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, o passala a una funzione |
| Dipendere dall'ordine di iterazione delle mappe | La documentazione permette che l'ordine cambi | Ordina prima le chiavi |
| Trattare una chiave mancante come errore | Ottieni il valore zero, o un panic con `!` | Usa `in` o `or` |
| `m['missing']!` | `V panic: map key does not exist` | Usa `or { ... }` |
| Struct come chiave | `map key type 'Key' not supported` | Usa una stringa o un enum |
| Array come chiave aspettandoti uguaglianza di contenuto | La ricerca è per identità; un nuovo letterale non trova | Usa una chiave stringa |
| Scrivere in una mappa senza `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Riferimento

| Forma | Significato |
|---|---|
| `map[K]V{}` | Mappa vuota |
| `{'a': 1, 'b': 2}` | Letterale (tipo inferito) |
| `m[k]` | Lettura, valore zero quando manca |
| `m[k] = v` | Inserisce o sostituisce (richiede `mut`) |
| `m[k]++` | Incrementa, partendo da zero |
| `k in m`, `k !in m` | Appartenenza |
| `m[k] or { default }` | Lettura con fallback |
| `m[k]!` | Lettura, panic quando manca |
| `m.len` | Numero di voci |
| `m.delete(k)`, `m.clear()` | Rimuove una / tutte |
| `m.keys()`, `m.values()` | Chiavi / valori (non contare sull'ordine) |
| `m.clone()` | Copia indipendente |
| `m == n` | Uguaglianza di contenuto |
| `for k, v in m`, `for k, mut v in m` | Itera (non contare sull'ordine) |

## Esercizi

1. Scrivi `fn invert(m map[string]int) map[int]string`.
2. Scrivi una funzione che riporta la parola più comune in una slice di stringhe.
3. Prevedi cosa fa `map[[]int]bool` quando memorizzi sotto un array e cerchi
   un letterale uguale, poi verificalo e spiega il risultato.

## Avanti

[Stringhe](ch08-03-strings.md)
