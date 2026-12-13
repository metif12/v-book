# Tipi Sum

Un tipo sum è un tipo che contiene esattamente uno di un insieme fisso di altri tipi. È
la risposta di V a "questo valore è o un cerchio o un rettangolo" senza
ricorrere a un'interfaccia o a un blob non tipizzato: il compilatore conosce ogni
variante possibile, e un `match` può gestire ciascuna con i campi giusti.

## Le basi

Dichiara un tipo sum con `type Name = A | B | C`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

Passare un `Circle` dove ci si aspetta uno `Shape` converte implicitamente. Dentro il
ramo `Circle` il compilatore restringe `s` a `Circle`, quindi `s.radius` è legale.
La conversione può anche essere esplicita: `Shape(c)`.

## `is` e `as`

`is` testa la variante, e dentro un `if` restringe il tipo:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` converte un valore sum in una variante quando sai già quale è:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

Un cast `as` sulla variante sbagliata è un panic a runtime, non un errore di compilazione.
Il panic recita `as cast: cannot cast main.Rectangle to main.Circle`. Preferisci
`match` o un controllo `is`.

## Più varianti in un ramo

Un ramo può elencare più di un tipo quando sono gestiti allo stesso modo:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

Il ramo non si restringe a una singola variante, quindi non puoi leggere campi specifici della variante
al suo interno.

## Metodi su un tipo sum

I metodi si attaccano al tipo sum come a qualsiasi altro tipo, e ognuno fa match su
`self`:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## Primitivi e array come varianti

Le varianti non devono essere struct - qualsiasi tipo va bene, inclusi primitivi,
array e riferimenti:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## Approfondimento

### I match devono essere esaustivi

Ogni variante del tipo sum deve apparire in un `match`, o il compilatore lo rifiuta:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

Una volta coperta ogni variante, aggiungere `else` è di per sé un errore: il compilatore
dice che il match è esaustivo e `else` è superfluo. Usa `else` solo finché
qualche variante è davvero non gestita.

### Uguaglianza e stampa

I valori sum si confrontano con `==` e `!=` quando i loro payload lo fanno, e stampano come il
tipo sum che avvolge la variante:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### Una dichiarazione `type` con un solo tipo è un tipo distinto

`type One = Circle` non è un alias: è un nuovo tipo con nome la cui unica variante
è `Circle`, e stampa come `One(Circle{...})`.

### I tipi sum possono contenere riferimenti

Una variante può essere un riferimento, il che evita a una struttura ricorsiva di copiare
i suoi figli:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| Manca una variante nel `match` | `` match must be exhaustive `` | Aggiungi il ramo o `else` |
| `else` quando tutte le varianti sono coperte | `` match expression is exhaustive, `else` is unnecessary `` | Rimuovi l'`else` |
| `s.radius` senza restringere | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | Usa un ramo `Circle` o `if s is Circle` |
| `s as Circle` su un `Rectangle` | Panic a runtime: `as cast: cannot cast ...` | Controlla prima con `is`, o usa `match` |
| Aggiungere `none` come variante | `` named sum type cannot have none as its variant `` | Usa `?Shape` per un tipo sum opzionale |
| Aspettarsi il dispatch dinamico di un'interfaccia | Un tipo sum è un insieme chiuso di tipi concreti | Usa un'interfaccia per il polimorfismo aperto |

## Riferimento

| Forma | Significato |
|---|---|
| `type S = A ...` | Dichiara un tipo sum; le varianti sono separate da `|` |
| `S(a)` | Converte una variante nel tipo sum |
| `match s { A { ... } B { ... } }` | Gestisce ogni variante, ristretta |
| `s is A` | Testa la variante; restringe dentro `if` |
| `s as A` | Converte a una variante; va in panic quando è sbagliato |

## Esercizi

1. Definisci `type Expr = int | string`, poi scrivi `describe(e Expr) string` con un `match`.
2. Aggiungi una variante `Square` a `Shape` e un metodo `perimeter()` che gestisce ogni variante.
3. Chiama `as` sulla variante sbagliata una volta, leggi il panic, poi riscrivila con `is`.

## Avanti

[Pattern Matching](ch06-03-pattern-matching.md)
