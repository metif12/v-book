# Struct Internals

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

## Next

[Capítulo 6: Enums y Tipos Suma](ch06-enums-and-sum-types.md)
