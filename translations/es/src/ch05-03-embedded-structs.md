# Structs Incrustados

Incrustar pone un struct dentro de otro sin un nombre de campo. Los campos y métodos del struct interno se promueven al externo, que es como V expresa relaciones "tiene un": un `Circle` tiene un `Point` y un radio, y puede usar los campos del punto directamente.

## Incrustar un valor

Escribe el nombre del tipo solo en una línea dentro del struct externo:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

El campo incrustado conserva su nombre de tipo, así que `p.Name.first` siempre está disponible como forma explícita. La promoción es lo que te permite escribir `p.first`.

## Inicializar campos promovidos

Un literal puede asignar los nombres promovidos directamente en lugar de construir el struct interno a mano:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

Ambos estilos son válidos; la forma explícita `Name: Name{...}` es más clara cuando varios structs incrustados comparten nombres de campo.

## Incrustar para métodos

La razón habitual para incrustar es la promoción de métodos. Un tipo pequeño y reutilizable trae su comportamiento consigo:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` tiene `text` propio y `age_seconds` de `Timestamp`, sin declarar nada.

## Resolver un choque de nombres

Cuando dos tipos incrustados exponen el mismo nombre, la referencia es ambigua y el compilador la rechaza:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

La solución es ser explícito en el punto de uso:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

Un campo declarado en el struct externo mismo gana sobre un único campo incrustado con el mismo nombre:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## Profundizando

### Un método externo anula uno promovido

Si el tipo externo declara un método con el mismo nombre que un método de un tipo incrustado, el externo gana para llamadas directas. El método incrustado sigue alcanzable a través del nombre del campo:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` es el método promovido, `c.describe()` es el de `Child`, y `c.Base.describe()` es el incrustado.

### Entre módulos, se promueven los miembros exportados

Incrustar un struct `pub` de otro módulo promueve sus campos `pub` y métodos `pub`, así que el tipo externo puede usarlos como propios:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Incrustar no es herencia

Un struct incrustado es un valor dentro de un struct, no una clase base. No hay despacho virtual: una llamada a método sobre un valor incrustado ejecuta el método propio de ese valor. Y un `Note` no se puede pasar donde se espera un `Timestamp` - pasa `note.Timestamp` en su lugar:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

Si necesitas polimorfismo - una función que acepte varios tipos - usa una interfaz o un tipo suma en su lugar; consulta [Capítulo 6](ch06-enums-and-sum-types.md).

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `o.value` con dos campos `value` incrustados | `` ambiguous field `value` `` | Califica: `o.Alpha.value` |
| Esperar que los campos promovidos sean un subtipo | Un `Note` no es un `Timestamp` | Pasa `note.Timestamp` |
| Olvidar inicializar el struct incrustado | Obtiene su valor cero | Asigna `Name: Name{...}` o los campos promovidos |
| Asumir que un método externo se anula virtualmente | El método externo simplemente gana por nombre | Llama `c.Base.describe()` para el interno |

## Referencia

| Forma | Significado |
|---|---|
| `struct Outer { Inner }` | Incrusta `Inner` como valor |
| `Outer{Inner: Inner{...}}` | Inicializa el valor incrustado explícitamente |
| `Outer{field: ...}` | Inicializa campos promovidos directamente |
| `o.field` | Acceso a campo promovido |
| `o.Inner.field` | Acceso a campo explícito |
| `o.method()` | Llamada a método promovido o anulado |
| `o.Inner.method()` | Llama explícitamente al método del tipo incrustado |

## Ejercicios

1. Incrusta un `Rect` en un `Frame` y muestra un método promovido en el `Frame`.
2. Escribe dos structs que ambos incrusten `Timestamp`, y llama `age_seconds` en cada uno.
3. Crea un choque de nombres deliberado y arréglalo siendo explícito en la llamada.

## Siguiente

[Modificadores de Acceso](ch05-04-access-modifiers.md)
