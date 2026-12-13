# Metodi

Un metodo è una funzione con un receiver: il valore su cui viene chiamato. Il
receiver si scrive tra parentesi prima del nome:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` è speciale: `println` e l'interpolazione di stringhe lo chiamano quando un tipo
lo definisce, ecco perché la struct stampa `(10, 20)` invece dei suoi campi
grezzi.

## I receiver valore lavorano su una copia

Un receiver senza `mut` è una copia del valore. Il metodo può leggerla, e
cambiarla cambierebbe solo la copia:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc` ha un receiver `mut`: cambia l'originale, e la variabile deve essere
dichiarata `mut` al punto di chiamata. `peek` non può cambiare nulla.

## Receiver puntatore

`&T` come receiver passa l'indirizzo invece del valore - utile per struct grandi
che vuoi solo leggere:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Metodi sugli alias

Anche un alias di tipo può avere metodi, ed è così che aggiungi comportamento a un
primitivo:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

Il cast `f64(c)` è necessario: un alias è un tipo distinto, e V converte
esplicitamente.

## Concatenazione

Un metodo che restituisce un valore si può concatenare:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## Approfondimento

- I metodi vivono nel namespace del tipo: `Point.str` e `Vec.str` non
  entrano in conflitto, ma non puoi sovraccaricare un nome sullo stesso tipo con tipi
  di parametri diversi.
- Un receiver `mut` è passato per riferimento - la stessa regola degli argomenti
  `mut` delle funzioni ([Funzioni](ch03-03-functions.md)).
- I set di metodi delle interfacce sono fatti di metodi, quindi un tipo "implementa" un'
  interfaccia avendo i metodi giusti (vedi
  [Funzionalità Avanzate](ch17-advanced-features.md)).

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Chiamare un metodo `mut` su un valore non `mut` | Errore di compilazione | Dichiara la variabile `mut` |
| Aspettarsi che un receiver valore muti | Cambia una copia | Usa un receiver `mut` |
| `fn str() string` senza receiver | È una funzione semplice, non un metodo | Aggiungi `(p Point)` |
| Dimenticare il tipo del receiver | Errore di compilazione | Scrivi il receiver esplicitamente |

## Esercizi

1. Dai a una struct `Rectangle` i metodi `area()` e `scale(factor int)`.
2. Definisci `str()` su una struct `Money` in modo che stampi `12.50 USD`.
3. Aggiungi un alias `Celsius` e i metodi `fahrenheit()` e `kelvin()`.

## Avanti

[Struct Incorporate](ch05-03-embedded-structs.md)
