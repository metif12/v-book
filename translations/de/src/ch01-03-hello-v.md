# Hallo, V!

Ein etwas interessanteres Programm:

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

Speichern Sie es als `hello.v` und führen Sie es aus:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## String-Interpolation

`${expr}` innerhalb eines Strings in einfachen Anführungszeichen wertet den Ausdruck aus und wandelt sein Ergebnis in Text um:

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

Jeder Ausdruck funktioniert, nicht nur ein Name: Arithmetik, Funktionsaufrufe, Feldzugriff.

Bei einer einfachen Variable können die Klammern entfallen:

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

`$name` ist die Kurzform für `${name}`; alles Komplexere braucht die Klammern.

## Interpolation konvertiert; `+` nicht

`+` verlangt auf beiden Seiten denselben Typ, daher lässt sich eine Zahl nicht an einen String kleben:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

Interpolation ist die Lösung - sie konvertiert alles:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variablen

`:=` deklariert eine Variable und initialisiert sie. Der Typ wird abgeleitet:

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

Variablen sind standardmäßig unveränderlich - siehe [Variablen und Veränderbarkeit](ch03-01-variables.md) für `mut`.

## Interpolation ruft `str()` auf

Bei einem Struct verwendet `${value}` seine `str()`-Methode, wenn es eine hat:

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

So geben benutzerdefinierte Typen sich selbst schön aus - siehe [Methoden](ch05-02-methods.md).

## Weiter

[Kapitel 2: Ein Projekt aufbauen](ch02-building-a-project.md)
