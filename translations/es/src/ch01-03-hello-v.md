# ¡Hola, V!

Un programa un poco más interesante:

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

Guárdalo como `hello.v` y ejecútalo:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## Interpolación de strings

`${expr}` dentro de un string entre comillas simples evalúa la expresión y convierte su resultado a texto:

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

Cualquier expresión funciona, no solo un nombre: aritmética, llamadas a funciones, acceso a campos.

Para una variable simple se pueden omitir las llaves:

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

`$name` es la forma abreviada de `${name}`; cualquier cosa más compleja necesita las llaves.

## La interpolación convierte; `+` no

`+` requiere que ambos lados sean del mismo tipo, así que un número no se puede pegar a un string:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

La interpolación es la solución - convierte cualquier cosa:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## Variables

`:=` declara una variable y la inicializa. El tipo se infiere:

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

Las variables son inmutables por defecto - consulta [Variables y Mutabilidad](ch03-01-variables.md) para `mut`.

## La interpolación llama a `str()`

Para un struct, `${value}` usa su método `str()` cuando lo tiene:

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

Así es como los tipos personalizados se imprimen bonito - consulta [Métodos](ch05-02-methods.md).

## Siguiente

[Capítulo 2: Construyendo un Proyecto](ch02-building-a-project.md)
