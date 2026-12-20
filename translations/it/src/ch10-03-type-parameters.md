# Parametri di tipo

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
