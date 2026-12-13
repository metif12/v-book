# Capitolo 10: Generics

I generics ti permettono di scrivere codice che funziona con qualsiasi tipo. Un parametro di tipo - il
`T` in `[T]` - sta per un tipo concreto scelto dal chiamante, quindi una definizione `Stack`
serve `Stack[int]`, `Stack[string]` e ogni altro tipo di elemento
senza rinunciare alla tipizzazione statica.

V risolve i generics a tempo di compilazione. Per ogni tipo che usi, il compilatore
produce una versione concreta del codice - l'output C di un programma che chiama
`max[int]` e `max[f64]` contiene due funzioni separate, una per tipo.

## Le basi

Una funzione generica dichiara i suoi parametri di tipo tra parentesi quadre:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T` viene inferito dagli argomenti, quindi `max(3, 7)` è `max[int]`. Puoi anche
nominare il tipo esplicitamente: `max[int](3, 7)`.

## Struct generiche

Anche una struct può portare parametri di tipo, e i metodi li ripetono:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

Il tipo dell'elemento deve essere scritto al punto di costruzione: `Stack{}` non può
inferire `T` dal nulla.

Una struct può avere diversi parametri, e un metodo li vede tutti:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## Cosa può fare un parametro di tipo

V non ha sintassi di vincoli: `fn sum[T: int]` è un errore di sintassi. Invece, `T`
può fare tutto ciò che i tipi con cui lo istanzi supportano:

- Operatori: `>` funziona per `int`, `f64` e `string`, quindi `max[T]` funziona per
  loro. Una struct senza `>` fallisce all'istanziazione.
- Metodi: una funzione generica può chiamare un metodo su `T` se ogni tipo con cui è
  chiamata lo ha:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- Conversioni e reflection: `T(0)` converte un letterale (per i tipi numerici),
  e `T.name` è il nome del tipo a tempo di compilazione:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- Rami a tempo di compilazione: `$if T is int` viene risolto per istanziazione:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## Approfondimento

**L'inferenza lavora dagli argomenti, non dal lato sinistro.** `Stack{}` fallisce
con "could not infer generic type `T` in generic struct `Stack[T]`"; scrivi
`Stack[int]{}`.

**Le funzioni generiche si compongono.** Una funzione può prendere un'altra funzione, e i
parametri di tipo fluiscono attraverso:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**Gli helper generici per mappe richiedono due parametri.** Il tipo della chiave e quello del
valore sono indipendenti:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**I metodi possono aggiungere il proprio parametro.** Il `T` del receiver e la
`U` del metodo sono separati:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**Le struct generiche possono contenere option**, ed è così che un contenitore
esprime uno slot vuoto:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**Esistono altre forme generiche**: interfacce (`interface Speaker[T]`), alias di
tipi sum (`type Value[T] = Foo | Bar`), e alias semplici (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**La reflection su una struct generica** è disponibile a tempo di compilazione:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## Errori comuni

| Errore | Cosa succede | Correzione |
|---|---|---|
| `Stack{}` | Errore di compilazione: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | Errore di sintassi: unexpected token `:` | V non ha vincoli; usa le operazioni che ti servono |
| `a > b` su una struct `T` | Errore di compilazione all'istanziazione | Dai al tipo l'operazione, o usa un altro tipo |
| Chiamare `x.hello()` su un `T` senza `hello()` | Errore di compilazione all'istanziazione | Passa solo tipi che lo implementano |
| Dimenticare il tipo a un letterale di struct | Errore di inferenza | Scrivi `Stack[int]{}` |

## Riferimento

| Forma | Significato |
|---|---|
| `fn f[T](x T) T` | Una funzione generica |
| `f[int](x)` | Istanziazione esplicita |
| `struct S[T] { }` | Una struct generica |
| `S[int]{}` | Istanziala |
| `fn (s S[T]) m() T` | Un metodo su una struct generica |
| `fn (s S[T]) m[U](...)` | Un metodo con il proprio parametro |
| `interface I[T] { }` | Un'interfaccia generica |
| `type L[T] = []T` | Un alias generico |
| `T(0)`, `sizeof(T)`, `T.name` | Operazioni dentro codice generico |
| `$if T is int { }` | Ramo di tipo a tempo di compilazione |
| `$for field in T.fields { }` | Reflection sui campi a tempo di compilazione |

## Esercizi

1. Scrivi `min[T]` e chiamala con valori `int`, `f64` e `string`.
2. Scrivi una `Queue[T]` generica con `push` e `pop() ?T`, e svuotala finché non
   restituisce `none`.
3. Scrivi `contains[T](items []T, x T) bool` usando `==`. Con quali tipi può essere
   chiamata, e perché?
