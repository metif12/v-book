# Flusso di Controllo

I programmi decidono e ripetono. V ha tre strumenti per farlo: `if`, `for` e
`match` (che ha la sua pagina in
[Enum e Tipi Sum](ch06-enums-and-sum-types.md)).

## If

La condizione deve essere un `bool`, le graffe sono sempre obbligatorie, e le parentesi
dei linguaggi simili a C sono opzionali:

```v
fn main() {
    age := 25
    if age >= 18 {
        println('Adult')
    } else if age >= 13 {
        println('Teenager')
    } else {
        println('Minor')
    }
}
```
```output
Adult
```

Non esiste la truthiness: `if 1 {` o `if 'text' {` non compilano. Confronta
esplicitamente - `if items.len > 0 {` invece di `if items.len {`.

## If come espressione

Un `if` produce un valore, quindi può inizializzare una variabile o stare dentro un'altra
espressione:

```v
fn main() {
    age := 25
    category := if age >= 18 { 'adult' } else { 'minor' }
    println(category)
    println(if age % 2 == 0 { 'even' } else { 'odd' })
}
```
```output
adult
odd
```

Entrambi i rami devono produrre lo stesso tipo.

## For

V ha una sola parola chiave per i cicli, `for`, con diverse forme:

| Forma | Itera su |
|---|---|
| `for {}` | per sempre - esci con `break` |
| `for i := 0; i < n; i++ {}` | contatore in stile C |
| `for i in 0 .. n {}` | un intervallo, `n` escluso |
| `for x in arr {}` | i valori dell'array |
| `for i, x in arr {}` | indice e valore dell'array |
| `for k, v in m {}` | chiave e valore della mappa |

```v
fn main() {
    for i in 0 .. 3 {
        println(i)
    }
    fruits := ['apple', 'banana']
    for i, fruit in fruits {
        println('${i}: ${fruit}')
    }
    m := {'a': 1}
    for k, v in m {
        println('${k}=${v}')
    }
}
```
```output
0
1
2
0: apple
1: banana
a=1
```

`0 .. 3` è `0, 1, 2`: il limite superiore non è incluso.

La forma in stile C c'è quando ti serve un contatore che gestisci tu:

```v
fn main() {
    for i := 0; i < 3; i++ {
        println(i)
    }
}
```
```output
0
1
2
```

## Break e continue

`break` esce dal ciclo, `continue` salta alla iterazione successiva:

```v
fn main() {
    nums := [1, 2, 3, 4, 5]
    mut total := 0
    for n in nums {
        if n == 4 {
            break
        }
        if n % 2 == 0 {
            continue
        }
        total += n
    }
    println(total)
}
```
```output
4
```

Somma 1 e 3, poi si ferma a 4: il totale è 4.

Un ciclo infinito con un `break` è un modo normale di scrivere "ripeti finché":

```v
fn main() {
    mut guard := 0
    for {
        guard++
        if guard == 2 {
            break
        }
    }
    println(guard)
}
```
```output
2
```

## Match

Un `match` sceglie un ramo per valore ed è controllato per esaustività sugli enum:

```v
fn main() {
    color := 'blue'
    match color {
        'red' { println('Red!') }
        'blue' { println('Blue!') }
        else { println('Other color') }
    }
}
```
```output
Blue!
```

Vedi [Pattern Matching](ch06-03-pattern-matching.md) per intervalli, tipi e tipi sum
nei pattern.

## L'operatore `in`

`in` verifica l'appartenenza a un array o a una chiave di mappa:

```v
fn main() {
    x := 3
    println(x in [1, 2, 3])
    ages := {'ada': 36}
    println('ada' in ages)
    println('bob' in ages)
}
```
```output
true
true
false
```

## Approfondimento

- Un intervallo `a .. b` con `a > b` gira zero volte, il che rende `for i in 0 .. n`
  sicuro per `n == 0`.
- L'ordine di iterazione delle mappe non è garantito. Ordina le chiavi se l'ordine conta.
- `for x in arr` copia ogni elemento in `x`. Per cambiare l'array stesso,
  indexalo (`for i in 0 .. arr.len { ... arr[i] ... }`) o usa una forma con elemento
  `mut` - i dettagli sono in [Collezioni](ch08-collections.md).

## Errori comuni

| Errore | Perché | Correzione |
|---|---|---|
| `if x {` con un numero | V non ha truthiness | `if x != 0 {` |
| `if x = 1 {` | `=` assegna; la condizione vuole un bool | `if x == 1 {` |
| Aspettarsi che `0 .. 5` includa 5 | La fine è esclusiva | Usa `0 .. 6` |
| Contare sull'ordine delle mappe | L'ordine di iterazione può cambiare | Ordina le chiavi |

## Esercizi

1. Stampa i numeri pari da 0 a 20 con un ciclo su intervallo.
2. Trova il primo numero in un array divisibile per 7, usando `break`.
3. Riscrivi un ciclo in stile C come ciclo su intervallo, e spiega quando la forma in stile C serve ancora.

## Avanti

[Capitolo 4: Ownership e Memoria](ch04-ownership-and-memory.md)
