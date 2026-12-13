# Errores Personalizados

El tipo de error de V es la interfaz `IError`: cualquier cosa con `msg() string` y `code() int` es un error. Una biblioteca puede devolver un error estructurado que lleva datos en lugar de una frase, y el llamador puede decidir qué significa un fallo concreto sin emparejar el mensaje.

## Lo básico

Cualquier tipo que implemente ambos métodos es un error:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

Una función que puede fallar devuelve un result: `!` para un result sin valor de éxito, o `!T` para un result que lleva uno.

## Leer los datos del error

Un error personalizado es un valor de struct normal devuelto por una función `!`. Como es un struct, el llamador puede leer sus campos tras una comprobación de tipo:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` comprueba el tipo dinámico y desenvuelve `err` a él dentro de la rama.

## Emparejar un tipo de error

`match` es la versión múltiple de `is`:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

A diferencia de un `match` sobre un tipo suma, el compilador no conoce todos los tipos de error que una función puede devolver - `err` es una interfaz `IError`. Un `match` sin `else` no hace nada en silencio para un error no emparejado, así que escribe siempre el `else`:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

Solo se imprime `after match`: el `BError` no emparejó ninguna rama y no se informó ningún error.

## Propagar un error personalizado

`or { return err }` reenvía el error sin cambios, incluido su tipo:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## Profundizando

**`code()` es obligatorio.** Un struct con solo `msg()` no es un error. Convertirlo a `IError` da un mensaje preciso - "`M` doesn't implement method `code` of interface `IError`" - mientras que devolverlo desde una función `!T` solo dice que no se puede usar como tipo de resultado. Incrustar el struct vacío `Error` aporta un `code()` de 0:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` no es `msg()`.** `IError.str()` devuelve el mensaje y añade el código cuando es positivo:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` devuelve un `MessageError`, no el `Error` vacío.** `error('plain')` tiene código 0, y `err is Error` es falso para él:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**Un error puede llevar un enum.** El código se puede derivar de un campo, lo que mantiene sincronizados el código numérico y los datos estructurados:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| Un struct con solo `msg()` | Error de compilación: no implementa `code()` | Añade `code()`, o incrusta `Error` |
| `match err` sin `else` | Los errores no emparejados se ignoran en silencio | Añade siempre `else` |
| Tratar `err` como un tipo concreto | Es un `IError` | Usa `err is T` o `match` |
| Aplanar datos en `error('...')` | Se pierde la estructura | Devuelve el struct |
| Esperar que `str()` sea igual a `msg()` | `str()` añade el código | Usa `msg()` |

## Referencia

| Forma | Significado |
|---|---|
| `IError` | La interfaz de error: `msg() string`, `code() int` |
| `error('message')` | Un `MessageError` con código 0 |
| `error_with_code('message', code)` | Un `MessageError` con un código |
| `err.msg()`, `err.code()`, `err.str()` | El mensaje, el código y la forma de presentación del error |
| `err is T` | Comprobación de tipo; `err` es un `T` dentro de la rama |
| `match err { T { } else { } }` | Despacha por el tipo de error |
| `struct E { Error }` | Hereda un `code()` por defecto |

## Ejercicios

1. Escribe un `ConfigError` que lleve la ruta de un archivo de configuración ausente, y devuélvelo desde una función `load_config(path string) !`.
2. Escribe `fn safe_div(a int, b int) ?int` y dos puntos de llamada: uno que propague, otro que sustituya un valor por defecto.
3. Convierte una función `!string` en una `?string` y anota qué cambia en cada punto de llamada.
