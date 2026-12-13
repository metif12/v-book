# Tipo Result

Un result es un valor que puede llevar un fallo: `!T` es o un `T` o un error. A diferencia de una excepción, el error es un valor ordinario devuelto al llamador, así que nada desenrolla el stack y nada se lanza más allá de tu código. El compilador te obliga a mirarlo.

## Lo básico

Una función que devuelve `!T` o devuelve un valor o un error:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

El bloque `or` se ejecuta en caso de fallo. Aquí la rama de fallo imprime y retorna, así que el camino de éxito puede usar `n` directamente.

## El valor de error

Dentro de un bloque `or` el fallo está disponible como `err`, un `IError` con un mensaje y un código numérico:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` crea un error con código 0; `error_with_code` asigna ambos. Los errores que vienen de la biblioteca estándar a menudo también llevan código - un error de `os` por un archivo ausente tiene código 2.

Un camino de fallo realista, con el mensaje que produjo el parser:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## Manejar un fallo

El bloque `or` puede producir el valor de reserva:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

También puede salir de la función: `or { return err }` reenvía el fallo sin cambios, y `or { panic(err) }` aborta.

Una guarda `if` desenvuelve en caso de éxito, y su rama `else` tiene `err`:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## Propagar

`!` después de una llamada devuelve el error a tu llamador:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` hace lo mismo explícitamente, y es el idioma cuando necesitas ejecutar código en medio:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## Profundizando

**Un result puede no llevar valor.** `!` solo significa "puede fallar, nada en caso de éxito" - la forma de una validación o una escritura:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Un result puede llevar varios valores.** `!(int, int)` es un par o un error, y `or` aporta un par:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` no puede devolver un result.** `fn main() !` es un error de compilación: `main` no puede devolver valores. Maneja el fallo dentro de `main`.

**`?` y `!` no son intercambiables.** Usar `?` sobre una llamada result está deprecado - el compilador dice "propagating a Result like an Option is deprecated, use `r(n)!`". Usar `!` sobre una llamada option es un error de compilación ("to propagate a Result, the call must also return a Result type").

**Los canales pueden informar un fallo al cerrar.** `ch.close(error('...'))` guarda un error en el canal; una vez drenado el buffer, leer de él ejecuta el bloque `or` con ese error en `err`:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `x := f()` cuando `f` devuelve `!T` | Error de compilación: la llamada debe tener un bloque `or` o `!` | Añade `or { ... }` o `!` |
| Descartar un resultado como sentencia | Advertencia: debería tener un bloque `or` o `!` | Manéjalo |
| `r()?` sobre un Result | Error de deprecación | `r()!` |
| `o()!` sobre un Option | Error de compilación: la llamada debe devolver un Result | `o()?` u `or` |
| `fn main() !` | Error de compilación: `main` no puede devolver valores | Maneja el error en `main` |
| Usar `err` fuera de `or`/`else` | Nombre indefinido | Mueve el código dentro del bloque |
| Un bloque `or` sin valor para una llamada `!T` | Error de compilación: el bloque debe aportar un `T` | Devuelve un valor, o `return`/`panic` |

## Referencia

| Forma | Significado |
|---|---|
| `!T` | Un `T` o un `IError` |
| `!` | Puede fallar, sin valor de éxito |
| `error('message')` | Un error con código 0 |
| `error_with_code('message', code)` | Un error con un código |
| `x or { fallback }` | Desenvuelve, o usa el valor de reserva |
| `x or { return err }` | Desenvuelve, o propaga |
| `x or { panic(err) }` | Desenvuelve, o aborta |
| `x!` | Propaga el error (el llamador devuelve `!T`) |
| `if x := f() { } else { }` | Desenvuelve; `err` está disponible en `else` |
| `err.msg()`, `err.code()` | El mensaje y el código del error |
| `!(A, B)` | Un result con varios valores |

## Ejercicios

1. Escribe `safe_div(a int, b int) !int` que devuelva `error('division by zero')` cuando `b == 0`. Manéjalo una vez con un valor por defecto y otra con `return err`.
2. Escribe una función `!(int, int)` y desestructúrala en un bloque `or`.
3. Abre un canal, ciérralo con `error('stopped')`, e imprime el mensaje desde el bloque `or` de una recepción.

## Siguiente

[Errores Personalizados](ch09-03-custom-errors.md)
