# Visibilidad

Un módulo es una frontera, y la visibilidad decide qué la cruza. V oculta todo por defecto: una declaración solo es usable dentro de su propio módulo hasta que la marcas `pub`. Ese valor por defecto es deliberado - la superficie de un módulo se mantiene pequeña a menos que su autor la abra - y el compilador lo impone en cada punto de uso.

## Lo básico

Empieza con un pequeño módulo de biblioteca y un programa que lo importa:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` sigue ejecutándose - `answer` lo llama dentro del módulo - pero el código fuera de `lib` no puede nombrarlo.

### Los tipos también tienen visibilidad

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

Desde `main`, `lib.User` y `lib.Role` son usables; `lib.Session` y `lib.Secret` no:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### Métodos

Un método es una función con un receptor, así que recibe `pub` como cualquier otra:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

Desde otro módulo, `inc` se puede llamar y `reset` no (`method 'lib.Counter.reset' is private`).

### Campos

Los campos de struct tienen su propia visibilidad, independiente de la del struct. Los modificadores son cabeceras de sección o prefijos en línea:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

Dentro del módulo propietario cada campo es alcanzable. Desde otro módulo el mismo struct se lee muy distinto:

| Modificador de campo | Mismo módulo | Otro módulo |
|---|---|---|
| (ninguno) | leer + escribir | sin acceso |
| `mut` | leer + escribir | sin acceso |
| `pub` | leer + escribir | leer |
| `pub mut` | leer + escribir | leer + escribir |

Dos filas sorprenden a la gente:

- `pub` es público pero **de solo lectura** fuera del módulo. Asignarle falla con `field 'b' of struct 'lib.Mixed' is immutable`.
- `pub mut` es público **y escribible** fuera del módulo. No es "mutable solo en el módulo padre".

Los literales de struct siguen las mismas reglas. Desde otro módulo puedes asignar campos `pub` y `pub mut`, pero nombrar un campo privado falla con `cannot access private field 'a' on 'lib.Mixed'`.

## Profundizando

- **La visibilidad es por módulo, no por archivo.** Dos archivos en `lib/` comparten acceso. Una función privada en `lib.v` se puede llamar desde `other.v` en el mismo directorio.
- **`v doc` es la vista de la API.** `v doc lib` imprime solo las declaraciones exportadas: constantes, funciones, tipos, campos y métodos públicos. Si algo falta en esa salida, otros módulos no pueden usarlo.
- **Los errores nombran la ruta del módulo.** Los mensajes incluyen la ruta completa, como `function 'modC.lib.priv_fn' is private`, que es preciso pero verboso.
- **`pub` en el tipo es independiente de `pub` en sus campos.** Un struct público con campos privados es normal: los llamadores pueden tenerlo y pasarlo, pero solo tu módulo puede leer o escribir el estado oculto.
- **Los alias de tipo son transparentes.** En 0.5.3 un `type Alias = string` no exportado todavía resuelve desde otro módulo, porque el alias se reemplaza por su tipo subyacente. Márcalo `pub` de todos modos: `v doc` omite un alias privado, así que no forma parte de la API documentada.
- **Prefiere métodos a campos `pub mut`.** Un campo público mutable deja que cualquier importador rompa tus invariantes. Un campo privado más métodos `pub fn` mantiene las comprobaciones en un solo lugar.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Llamar una función privada desde otro módulo | `function 'lib.priv_fn' is private` | Márcala `pub`, o expón un wrapper público |
| Leer una constante privada | `constant 'lib.priv_c' is private` | Añade `pub` |
| Usar un struct privado | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | Decláralo `pub struct` |
| Leer un campo privado | `field 'lib.Mixed.a' is not public` | Marca el campo `pub` |
| Escribir un campo `pub` | `field 'b' of struct 'lib.Mixed' is immutable` | Usa `pub mut` o un método setter |
| Esperar que `mut` exporte un campo | Otros módulos siguen sin verlo | Usa `pub mut` |
| Nombrar un campo privado en un literal | `cannot access private field 'a' on 'lib.Mixed'` | Usa una función constructora |
| Llamar un método privado | `method 'lib.PubStruct.priv_method' is private` | Añade `pub` al método |

## Referencia

| Declaración | ¿Visible fuera del módulo? |
|---|---|
| `fn f()` | No |
| `pub fn f()` | Sí |
| `const c = 1` | No |
| `pub const c = 1` | Sí |
| `struct S {}` | No |
| `pub struct S {}` | Sí |
| `enum E {}` / `pub enum E {}` | No / Sí |
| `type A = int` / `pub type A = int` | El alias resuelve de ambos modos; `pub` lo documenta |
| `fn (s S) m()` | No |
| `pub fn (s S) m()` | Sí |

## Ejercicios

1. Construye un módulo `bank` con un campo `balance` privado y métodos públicos `balance()` y `deposit()`. Intenta cambiar el saldo desde `main` y lee el error.
2. Añade un campo `pub` y un campo `pub mut` al mismo struct. Desde otro módulo, descubre a cuál puedes asignar y a cuál no.
3. Ejecuta `v doc` sobre tu módulo y compara su salida con el código fuente. ¿Qué declaraciones desaparecieron?

## Siguiente

[VPM](ch07-03-vpm.md)
