# Ciao, V!

Un programma leggermente più interessante:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

Salvalo come `hello.v` ed eseguilo:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## Interpolazione delle stringhe

`${expr}` dentro una stringa con apici singoli valuta l'espressione e converte
il suo risultato in testo:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

Funziona qualsiasi espressione, non solo un nome: aritmetica, chiamate di
funzione, accesso ai campi.

Per una semplice variabile le graffe si possono omettere:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` è la scorciatoia per `${name}`; qualsiasi cosa più complessa richiede le graffe.

## L'interpolazione converte; `+` no

`+` richiede che entrambi i lati siano dello stesso tipo, quindi un numero non si
può incollare a una stringa:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

L'interpolazione è la soluzione - converte qualsiasi cosa:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variabili

`:=` dichiara una variabile e la inizializza. Il tipo viene inferito:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

Le variabili sono immutabili per impostazione predefinita - vedi
[Variabili e Mutabilità](ch03-01-variables.md) per `mut`.

## L'interpolazione chiama `str()`

Per una struct, `${value}` usa il suo metodo `str()` quando ne ha uno:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

È così che i tipi personalizzati si stampano in modo carino - vedi
[Metodi](ch05-02-methods.md).

## Avanti

[Capitolo 2: Costruire un Progetto](ch02-building-a-project.md)
