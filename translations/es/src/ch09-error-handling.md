# Capítulo 9: Manejo de Errores

En la mayoría de los lenguajes un fallo es una excepción: desenrolla el stack y puede aterrizar en cualquier parte. En V un fallo es un valor, y el llamador tiene que manejarlo. Hay dos formas:

- **Option** `?T` - o un `T` o `none`. Úsalo cuando la única respuesta útil es "no hay nada".
- **Result** `!T` - o un `T` o un error. Úsalo cuando algo salió mal y el llamador quizá quiera saber por qué.

El compilador rastrea ambos, así que no puedes usar el valor de una llamada que puede fallar sin manejarlo o propagarlo. Este capítulo cubre los dos tipos, el bloque `or` que los maneja, y cómo definir tus propios tipos de error. Sus tres secciones entran en cada parte en detalle.

## Lo básico

Una función option devuelve un valor o `none`:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

Una función result devuelve un valor o un error:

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

## Dos formas, una idea

| | Option `?T` | Result `!T` |
|---|---|---|
| Valor de éxito | el `T` | el `T` |
| Valor de fallo | `none` | un `IError` |
| Se propaga con | `?` | `!` |
| Se maneja con | `or { }`, guarda `if` | `or { }`, guarda `if` |

La sintaxis de manejo es la misma para ambos. Lo que difiere es el valor de fallo: `none` no lleva información, un error lleva un mensaje y un código.

## Manejar un fallo

`or { }` es el caballo de batalla. El bloque se ejecuta solo en caso de fallo, y su última expresión es el valor de reserva:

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

El bloque también puede salir de la función en lugar de producir un valor:

- `or { return }` - abandonar, en una función sin valor de retorno.
- `or { return none }` - convertir el fallo en `none`, en una función `?T`.
- `or { return err }` - reenviar el fallo sin cambios, en una función `!T`.
- `or { panic(err) }` - abortar, cuando el fallo no es recuperable.

Una guarda `if` desenvuelve en caso de éxito y le da al fallo su propia rama:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## Propagar

Dentro de una función option, `?` después de una llamada devuelve `none` hacia arriba. Dentro de una función result, `!` devuelve el error hacia arriba:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` solo propaga un option y `!` solo propaga un result. El compilador comprueba que el llamador devuelva el tipo correspondiente.

## Profundizando

- **`err` tiene ámbito.** Existe solo dentro de un bloque `or` o de la rama `else` de una guarda `if`. Es un `IError`, con `msg()` y `code()`.
- **`main` no puede fallar.** `fn main() !` es un error de compilación ("function `main` cannot return values"), así que maneja el resultado dentro de `main`.
- **Los options no son booleanos.** `if x` donde `x` es `?int` es un error de compilación; usa `if x != none`, una guarda `if`, u `or`.
- **`match` no desenvuelve.** En `match opt { none { } else { } }` la rama `else` sigue conteniendo el option, no el valor.
- **Los canales pueden llevar un fallo.** `ch.close(error('producer stopped'))` hace que `<-ch or { }` exponga ese error como `err` una vez drenado el buffer.

Un fallo que no puedes manejar es un error de programación, y `panic` es la herramienta correcta para él: un estado imposible, un invariante roto. Devuelve un error para todo lo que un llamador podría razonablemente recuperar: un archivo ausente, entrada mala, una petición fallida. La I/O de la biblioteca estándar devuelve errores; reserva `panic` para estados que nunca deberían ocurrir.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `x := f()` cuando `f` devuelve `!T` o `?T` | Error de compilación: la llamada debe tener un bloque `or` o `!`/`?` | Añade `or { ... }` o propaga |
| Descartar un resultado como sentencia | Advertencia: debería tener un bloque `or` o `!` | Manéjalo |
| `if x` donde `x` es `?int` | Error de compilación: tipo no bool `?int` usado como condición if | `if x != none`, o una guarda `if` |
| `or { none }` | Error de compilación: el bloque `or` debe aportar un valor de tipo `T` | `or { return none }` |
| `r()?` sobre un Result | Error de deprecación: propagar un Result como un Option | Usa `r()!` |
| `o()!` sobre un Option | Error de compilación: para propagar un Result, la llamada debe devolver un Result | Usa `o()?` u `or` |
| `fn main() !` | Error de compilación: `main` no puede devolver valores | Maneja el error dentro de `main` |
| Usar `err` fuera de `or`/`else` | Nombre indefinido | Mueve el código al bloque |

## Referencia

| Forma | Significado |
|---|---|
| `?T` | Option: un `T` o `none` |
| `!T` | Result: un `T` o un `IError` |
| `!` | Result sin valor de éxito |
| `none` | La ausencia de un valor |
| `error('message')` | Un valor de error con un mensaje |
| `error_with_code('message', code)` | Un valor de error con un mensaje y un código |
| `x or { fallback }` | Desenvuelve, o ejecuta el bloque |
| `x?` | Propaga `none` (el llamador devuelve `?T`) |
| `x!` | Propaga el error (el llamador devuelve `!T`) |
| `if x := f() { } else { }` | Desenvuelve en la rama de éxito |
| `if x != none { }` | Comprueba un option, desenvuelto dentro de la rama |
| `err` | El fallo dentro de `or`/`else` |
| `err.msg()`, `err.code()` | El mensaje y el código del error |

## Ejercicios

1. Escribe `half(n int) ?int` que devuelva `none` para un `n` impar. Llámalo una vez con `or { 0 }` y otra con `or { return }`.
2. Escribe `read_text(path string) !string` alrededor de `os.read_file`. Llámalo con `or { panic(err) }` y con un string de reserva.
3. Llama una función `!int` desde dentro de una función `?int`. Lee el error del compilador, luego arréglalo con `or { return none }`.

El resto de este capítulo cubre cada pieza a su vez: [Tipo Option](ch09-01-option-type.md), [Tipo Result](ch09-02-result-type.md), y [Errores Personalizados](ch09-03-custom-errors.md).
