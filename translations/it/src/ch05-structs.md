# Capitolo 5: Struct

Una struct è un gruppo di campi con un nome: un nuovo tipo costruito da quelli esistenti. È
così che V modella un punto, un utente, una configurazione o un nodo di un albero, ed è la forma
che prende la maggior parte dei dati di un programma. V non ha classi - le struct contengono i dati, e
i metodi sono funzioni attaccate a un tipo - quindi questo capitolo copre tutta la
storia degli oggetti: definire struct, dar loro metodi, comporle per
incorporamento, e controllare cosa possono vedere gli altri moduli.

## Le basi

Una dichiarazione di struct elenca i campi come `name type`, e un letterale di struct li riempie
per nome:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

I campi si leggono con un punto. Esiste anche una forma posizionale, `Point{10, 20}`,
che segue l'ordine di dichiarazione - utile per tipi corti, rischiosa quando
l'ordine cambia.

I campi delle struct sono immutabili per impostazione predefinita, e così la variabile che contiene la
struct. Cambiare un campo richiede `mut` in entrambi i posti:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` è un'intestazione di sezione: ogni campo sotto di essa è mutabile su un'istanza
`mut`. `pub:`, `pub mut:` e le forme inline come `pub mut d int` controllano
la visibilità e sono coperte in [Modificatori di Accesso](ch05-04-access-modifiers.md).

## Metodi

Un metodo è una funzione il cui primo parametro è il suo receiver:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

Un receiver valore lavora su una copia; un receiver `mut` può cambiare l'originale.
`str()` è speciale: `println` e l'interpolazione di stringhe lo chiamano, ecco perché
`p` stampa `(3, 4)` invece del dump predefinito dei campi. I dettagli, inclusi
i receiver puntatore, sono in [Metodi](ch05-02-methods.md).

## Struct incorporate

L'incorporamento mette una struct dentro un'altra senza un nome di campo. I campi e i metodi del tipo interno
sono promossi a quello esterno:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

Questa è composizione, non ereditarietà: non c'è dispatch virtuale, e un
`Circle` non è un `Point`. Vedi [Struct Incorporate](ch05-03-embedded-structs.md).

## Modificatori di accesso

I campi sono privati al loro modulo per impostazione predefinita. `pub` rende un campo leggibile
da altri moduli, e `pub mut` lo rende leggibile ma ancora scrivibile solo
dentro il modulo padre:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

La matrice completa, più la visibilità di metodi e dichiarazioni, è in
[Modificatori di Accesso](ch05-04-access-modifiers.md).

## Approfondimento: la copia di una struct è superficiale

Assegnare una struct copia i suoi campi. I campi scalari sono copiati per davvero, ma
i campi array, mappa e stringa sono header che puntano a dati condivisi, quindi la copia
condivide quei dati:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n` resta `1` (la struct interna è stata copiata), mentre `h.items` cambia
(il buffer dell'array è condiviso). È la stessa divisione valore-versus-riferimento delle
variabili semplici, descritta in
[Variabili e Mutabilità](ch03-01-variables.md).

Le dichiarazioni di struct accettano anche attributi che cambiano come vengono costruiti i letterali
o come il tipo è disposto. I più comuni sono `@[required]` (un campo
deve essere impostato in ogni letterale), `@[params]` (un argomento struct finale può essere
omesso), `@[noinit]` (il tipo non può essere costruito fuori dal suo modulo) e
`@[packed]` (nessun padding tra i campi, per l'interop con C). Ognuno è dimostrato in
[Definire Struct](ch05-01-defining-structs.md).

## In questo capitolo

| Pagina | Cosa copre |
|---|---|
| [Definire Struct](ch05-01-defining-structs.md) | Dichiarazioni, letterali, default, sintassi di aggiornamento, attributi |
| [Metodi](ch05-02-methods.md) | Receiver, `str()`, receiver puntatore, concatenazione |
| [Struct Incorporate](ch05-03-embedded-structs.md) | Promozione di campi e metodi, conflitti di nomi |
| [Modificatori di Accesso](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, confini tra moduli |
| [Struct Internals](ch05-06-struct-internals.md) | |

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `p.x = 5` su un campo dichiarato `x int` | `` field `x` of struct `Point` is immutable `` | Dichiara il campo sotto `mut:` e la variabile `mut` |
| Cambiare un campo attraverso una variabile non `mut` | La variabile è immutabile | Scrivi `mut p := ...` |
| Dare per scontato che una copia di struct copi in profondità gli array | Entrambe le copie condividono il buffer dell'array | Clona il campo: `h2.items = h.items.clone()` |
| Trattare l'incorporamento come ereditarietà | Un `Circle` non è accettato dove ci si aspetta un `Point` | Passa `c.Point`, o usa un'interfaccia |
| Letterale posizionale dopo aver riordinato i campi | I valori finiscono nei campi sbagliati, o errore di tipo | Usa campi con nome: `Point{x: 1, y: 2}` |

## Esercizi

1. Modella un `Book` con `title`, `author` e un campo `tags []string`, poi stampalo con un metodo `str()`.
2. Dai a una struct `Counter` un metodo `increment()` con receiver `mut` e chiamalo tre volte.
3. Incorpora una struct `Timestamp` in una `Note`, poi chiama il metodo promosso attraverso la `Note`.

## Avanti

[Capitolo 6: Enum e Tipi Sum](ch06-enums-and-sum-types.md)
