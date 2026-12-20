# Definiendo Structs

Un struct agrupa valores relacionados bajo un nombre. Es la forma que tiene V de crear un tipo nuevo que lleva datos, y es la forma que toma la mayor parte de los datos de un programa. Esta página cubre la declaración en sí: campos, literales, valores por defecto, sintaxis de actualización, y los atributos que cambian cómo se construye o se dispone un struct.

## Lo básico

Una declaración lista los campos como `name type`:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

Un literal también puede ser posicional - los valores siguen el orden de la declaración - y un literal vacío rellena cada campo omitido con su valor por defecto:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

Los literales posicionales son compactos, pero se rompen en silencio cuando un campo se reordena o se inserta. Usa campos con nombre para cualquier cosa más larga que un par.

Los campos son inmutables por defecto, incluso a través de una variable `mut`. Para asignar a un campo, el campo mismo debe declararse bajo `mut:` (o con un `mut` en línea), y la variable debe ser `mut`:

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

## Valores por defecto

El valor por defecto de un campo se escribe en la declaración y se aplica siempre que un literal no asigne ese campo:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

Sin un valor por defecto, un campo obtiene el valor cero de su tipo: `0`, `false`, `''`, `[]int{}` y así sucesivamente. Por eso `Point{}` compila aunque no nombre ningún campo.

## Campos requeridos

`@[required]` elimina esa comodidad: el campo debe asignarse en cada literal.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## Literales anidados

Un campo cuyo tipo es otro struct se rellena con otro literal. El nombre del campo interno se escribe a la izquierda, el valor a la derecha:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` alinea los nombres de campo de un literal, por eso los ejemplos muestran los dos puntos en columna.

## Sintaxis de actualización de struct

`...u` copia cada campo de `u` en el nuevo literal, luego los campos listados después sobrescriben lo que quieras cambiar:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

Es el sustituto de V para los argumentos opcionales de constructor: el struct fuente aporta los campos aburridos, y el lugar de la llamada nombra solo lo que cambia.

## Argumentos struct finales

Un struct marcado `@[params]` se puede pasar como un literal final cuyo nombre y llaves se omiten:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

Sin `@[params]`, la última llamada necesitaría al menos un campo: `make_button(text: '')`. Así consigue V argumentos con nombre y opcionales sin añadirlos al lenguaje.

## Literales de referencia y structs anónimos

`&T{...}` construye un valor de struct y produce una referencia a él; el acceso a campos se ve igual:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

Un struct no necesita nombre cuando se usa una vez, por ejemplo como parámetro o como tipo de campo:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

Son cómodos para formas de un solo uso; una vez que la forma se reutiliza, dale un nombre.

## Siguiente

[Métodos](ch05-02-methods.md)
