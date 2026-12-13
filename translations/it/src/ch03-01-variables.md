# Variabili e Mutabilità

Una variabile è un nome per un valore. V ti dà un solo tipo di variabile per impostazione predefinita:
una immutabile. Se un nome deve puntare a un nuovo valore più tardi, lo dici con
`mut`. Quella singola regola - immutabile a meno che non sia marcata - è l'abitudine che il linguaggio
chiede, e il compilatore la impone.

## Le basi

`:=` dichiara una variabile e le dà il suo primo valore. Il tipo viene inferito
da quel valore:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name` è una `string`, perché `'V'` è un letterale stringa.

## Immutabili per impostazione predefinita

Provare a cambiarla è un errore di compilazione:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

Il messaggio nomina la variabile e la correzione. Aggiungi `mut` e l'assegnazione è
permessa:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut` non è un tipo - `name` è ancora una `string`. È un permesso controllato
a tempo di compilazione, e non costa nulla a tempo di esecuzione.

## Contatori e assegnazione composta

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## Dichiarazione e assegnazione sono diverse

`:=` dichiara un nome; `=` assegna un nuovo valore a un nome che esiste già.
Dichiarare lo stesso nome due volte è un errore, e V non permette nemmeno a un blocco interno
di ombreggiare un nome esterno:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

Usa un nome diverso, o assegna con `=`:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## Più variabili in una volta

`:=` e `=` funzionano su più nomi, il che rende uno scambio una riga sola. Ogni
nome che cambierà ha bisogno del suo `mut`:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## Scartare un valore

`_` è l'identificatore vuoto: accetta un valore che non ti serve, il più delle volte uno
di più valori di ritorno.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## Inferenza e conversione esplicita

I letterali hanno un tipo predefinito: `42` è `int`, `3.14` è `f64`, `'hi'` è
`string`, `true` è `bool`. V non converte mai tra loro implicitamente - quando ti
serve un altro tipo, converti esplicitamente:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int` è la parola macchina: 8 byte su una build a 64 bit, 4 su una a 32 bit. Vedi
[Tipi di Dato](ch03-02-data-types.md) per ogni tipo primitivo.

## Costanti

`const` dà un nome a un valore fissato a tempo di compilazione. Le costanti si dichiarano fuori
dalle funzioni e non sono mai mutabili:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## Approfondimento: cosa contiene una variabile

L'assegnazione si comporta diversamente per due gruppi di tipi:

- **Tipi valore** - `int`, `f64`, `bool`, `rune`, struct, array a dimensione fissa:
  `b := a` copia il valore. Cambiare `b` non può cambiare `a`.
- **Tipi simili a riferimenti** - `string`, array, mappe, canali: la variabile è
  un piccolo header che punta a dati condivisi. `b := a` copia l'header, non i
  dati, quindi entrambi i nomi vedono lo stesso buffer. Usa `.clone()` per una copia
  indipendente.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

Questo conta quando un array viene passato a una funzione o memorizzato in una struct. Il
quadro completo, incluso quando V copia e quando condivide, è in
[Capitolo 4: Ownership e Memoria](ch04-ownership-and-memory.md).

Una variabile inutilizzata è solo un avviso, ma vale la pena correggerlo -
di solito significa un errore di battitura:

```v
fn main() {
    unused := 1
}
```

Un'altra cosa che sorprende chi viene da altri linguaggi: l'overflow degli interi
avvolge silenziosamente invece di andare in panic. Il massimo di `i64` più uno è
il minimo di `i64`.

## Errori comuni

| Errore | Cosa dice il compilatore | Correzione |
|---|---|---|
| Assegnare a una variabile non `mut` | `` `x` is immutable, declare it with `mut` to make it mutable `` | Scrivi `mut x := ...` |
| Dichiarare un nome due volte | `` redefinition of `x` `` | Assegna con `=`, o scegli un nuovo nome |
| Mischiare `int` e `f64` | Un errore di tipi non corrispondenti | Converti esplicitamente: `f64(n)` |
| Aspettarsi che `:=` riassegni | `` redefinition of `x` `` | Usa `=` |

## Esercizi

1. Dichiara `mut score := 10`, aggiungi 5, raddoppia, poi stampa.
2. Scambia due numeri in una sola istruzione senza una terza variabile.
3. Prevedi cosa stampa `println(int(2.9))`, poi verifica.

## Avanti

[Tipi di Dato](ch03-02-data-types.md)
