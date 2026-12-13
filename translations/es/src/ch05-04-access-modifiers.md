# Modificadores de Acceso

V oculta todo por defecto. Abres exactamente lo que pretendes compartir, en dos niveles: declaraciones completas, y campos individuales de struct.

## Las declaraciones son privadas a su módulo

Una función, struct, enum, constante o tipo solo es visible dentro de su propio módulo a menos que se marque `pub`:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

Una función pública puede devolver un tipo privado: el llamador puede usar el valor y sus campos públicos sin nombrar el tipo. Consulta [Sistema de Módulos](ch07-01-module-system.md) para cómo se organizan los módulos.

## Campos de struct: cinco opciones

Los campos de struct son privados e inmutables por defecto. `pub` y `mut` cambian eso, como cabecera de sección o en línea antes de un solo campo:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

Los modificadores en línea conservan el orden de declaración:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

Un modificador en línea se aplica solo a ese campo (o grupo separado por comas); los campos siguientes vuelven a las reglas de la sección.

## Qué permite cada combinación

| Modificador de campo | Mismo módulo | Otro módulo |
|---|---|---|
| (ninguno) | leer | sin acceso |
| `mut` | leer + escribir | sin acceso |
| `pub` | leer | leer |
| `pub mut` | leer + escribir | leer + escribir |
| `__global` | leer + escribir | leer + escribir |

Un campo solo es escribible si es `mut` o `pub mut` (o `__global`): declarar la *variable* `mut` no basta. `pub` solo es de solo lectura en todas partes, incluso dentro de su propio módulo.

`__global` es feo a propósito - es una escapatoria cuasi-global y no se recomienda.

## Un ejemplo trabajado

Todo lo siguiente es un módulo, así que cada campo es alcanzable:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

Desde otro módulo el mismo struct se lee distinto:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## Los métodos también tienen visibilidad

Un método es `pub` como cualquier función:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## Profundizando

- La visibilidad se comprueba por módulo, no por archivo: dos archivos del mismo módulo comparten acceso.
- `pub` en el struct es independiente de `pub` en sus campos - un struct público puede tener campos privados.
- Los campos privados siguen siendo inicializables desde dentro del módulo con un literal de struct; fuera, el literal no puede nombrarlos.
- V reciente también permite modificadores de campo en línea (`pub mut d int`), que vfmt conserva.

## Errores comunes

| Error | Por qué | Solución |
|---|---|---|
| `u.name` desde otro módulo | Los campos privados son solo del módulo | Añade un método público |
| El struct es `pub`, los campos no | Los campos tienen su propia visibilidad | Marca también los campos |
| Esperar que `mut` exporte un campo | `mut` es privado al módulo | Usa `pub mut` |
| Escribir un campo `pub` | `pub` es de solo lectura en todas partes | Usa `pub mut` |

## Ejercicios

1. Define un `BankAccount` cuyo saldo sea privado, con métodos `pub` `balance()` y `deposit()`.
2. Explica qué expone y qué no expone `pub` en un struct.
3. ¿Por qué `__global` se escribe así?

## Siguiente

[Capítulo 6: Enums y Tipos Suma](ch06-enums-and-sum-types.md)
