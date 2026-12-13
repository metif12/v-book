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

## Imprimir y comparar

`println` imprime un struct campo por campo, y dos structs del mismo tipo se comparan con `==`:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

Un struct con un método `str()` se imprime a través de él - consulta [Métodos](ch05-02-methods.md).

## Profundizando

### Una asignación de struct copia los campos, no los datos detrás

Los structs son tipos de valor: `b := a` copia cada campo. Para campos escalares eso es una copia completa, pero los campos de array, map y string son cabeceras que apuntan a datos compartidos, así que la copia alias el mismo buffer:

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
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` se queda en `1`, pero `h.items` también cambia. Clona el campo array cuando la copia deba ser independiente: `h2.items = h.items.clone()`.

### Disposición y atributos

Los campos de struct se rellenan para alinearse, que normalmente es lo que quieres y a veces lo que debes evitar cuando el struct cruza hacia C:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` elimina el relleno (`5` bytes en lugar de `8` aquí). Úsalo para formatos binarios e interoperabilidad con C, donde la disposición es parte del contrato.

Un campo de un byte se escribe `u8`: `byte` no es un tipo en V actual, así que `b byte` falla con un error de tipo desconocido.

Un nombre de campo puede ser una palabra clave como `type` - se acepta en posición de campo:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` en un struct bloquea todo literal desde fuera de su módulo, así que la única forma de obtener un valor es una función de fábrica. Es como una biblioteca impone un invariante durante la construcción:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `p.x = 5` en un campo declarado `x int` | `` field `x` of struct `Point` is immutable `` | Declara el campo bajo `mut:` y la variable `mut` |
| Olvidar un campo marcado `@[required]` | `` field `Request.id` must be initialized `` | Asígnalo en el literal |
| Literal posicional tras reordenar campos | Los valores caen en campos equivocados, o error de tipo | Usa campos con nombre |
| Esperar que una copia de struct copie arrays en profundidad | Ambas copias comparten el buffer del array | Clona el campo explícitamente |
| Llamar a una función `@[params]` sin campos | Funciona solo con `@[params]`; si no `` expected 1 argument, but got 0 `` | Añade el atributo o pasa un campo |
| Asumir que `@[packed]` es gratis | La disposición es exactamente el tamaño de los campos, sin relleno de alineación | Úsalo solo para datos sensibles a la disposición |

## Referencia

| Forma | Significado |
|---|---|
| `T{field: value}` | Literal con nombre |
| `T{value1, value2}` | Literal posicional, orden de declaración |
| `T{}` | Cada campo con su valor por defecto o cero |
| `&T{...}` | Una referencia a un valor de struct; la expresión tiene tipo `&T` |
| `...other` | Copia cada campo de `other`, luego sobrescribe |
| `@[required]` | El campo debe asignarse en cada literal |
| `@[params]` | El argumento struct final se puede omitir |
| `@[noinit]` | Sin literales fuera del módulo declarante |
| `@[packed]` | Sin relleno entre campos |
| `struct { ... }` | Tipo de struct anónimo |

## Ejercicios

1. Modela un rectángulo con `width` y `height`, dale un valor por defecto de `1`, e imprime dos instancias que difieren en un campo.
2. Escribe `fn birthday(u User) User` usando sintaxis de actualización, luego imprime el usuario viejo y el nuevo.
3. Marca un campo `@[required]`, confirma que el literal vacío falla, luego construye uno válido.

## Siguiente

[Métodos](ch05-02-methods.md)
