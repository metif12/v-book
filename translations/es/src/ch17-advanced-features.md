# Capítulo 17: Características Avanzadas

La mayor parte de V es código ordinario: valores, funciones, flujo de control. Este capítulo trata de la capa por encima de eso - las partes del lenguaje que se ejecutan mientras el programa todavía se compila. Los atributos le dicen algo al compilador sobre una declaración, `$if` y `$for` deciden qué contendrá el programa, y la sobrecarga de operadores y la reflexión en tiempo de compilación permiten que un tipo se describa a sí mismo. Bien usados, eliminan duplicación y no cuestan nada en tiempo de ejecución.

## Lo básico

### Atributos

Un atributo es una instrucción al compilador escrita en `@[...]` justo antes de una declaración. Se aplica solo a esa declaración, y varios se pueden combinar con `;`.

`@[deprecated]` marca un elemento como viejo. El compilador advierte dondequiera que se siga usando, y un argumento añade el motivo:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

Las advertencias son mensajes en tiempo de compilación en stderr - el programa igual se ejecuta.

`@[inline]` pide al compilador de C que pegue una función pequeña en sus puntos de llamada, eliminando la sobrecarga de la llamada a costa de un binario más grande:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` marca una función como una que hace cosas peligrosas. Se advierte a los llamadores a menos que la llamen dentro de un bloque `unsafe`:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### Condiciones en tiempo de compilación: `$if`

`$if` es un `if` que el compilador evalúa y elimina. La rama falsa no se compila en absoluto, así que incluso puede contener código que solo existe en otra plataforma.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` es la bandera que activa `v -g`. `custom ?` es una bandera tuya: el `?` significa "¿se pasó `-d custom`?", así que `v -d custom run main.v` cambia esa rama. La misma forma funciona para las banderas integradas - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - y la lista completa está en la sección de referencia.

### Bucles en tiempo de compilación: `$for`

`$for` desenrolla su cuerpo una vez por elemento de una fuente que el compilador conoce. Dos fuentes cotidianas son los segmentos de un string en tiempo de compilación y los valores de un enum:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

Cada iteración es código generado: `segment` es un literal de string en su propio ámbito, y el `$if` se decide por separado para cada uno.

## Profundizando

### `$if` en código genérico

Dentro de una función genérica el parámetro de tipo `T` se conoce en tiempo de compilación, así que `$if T is ...` permite que una función tenga un cuerpo distinto por tipo - sin interfaz, sin comprobación de tipo en tiempo de ejecución:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### Leer valores de `-d` con `$d`

Una bandera `-d` puede llevar un valor, y `$d('name', default)` lo lee en tiempo de compilación. El tipo sigue al valor por defecto:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` imprime `level = 3`; sin la bandera se usa el valor por defecto.

### Atributos que dependen de la compilación

`@[if condition]` compila una declaración solo cuando la condición se cumple, que es como un helper solo-de-debug existe en compilaciones debug y desaparece en compilaciones release:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

Solo las funciones que no devuelven nada pueden llevar `@[if]`, porque un llamador no puede usar un valor que puede no existir.

### Reflexión en tiempo de compilación

Cada struct lleva metadatos que el compilador puede leer: los nombres y tipos de sus campos, y los atributos escritos sobre ellos. `$for field in T.fields` recorre esos metadatos, y `$if field.typ is ...` los estrecha.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` es acceso a campo por un nombre en tiempo de compilación. Solo funciona fuera de la interpolación de strings - asígnalo primero a una local.

La misma maquinaria escribe código de validación una vez para cada campo:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

El bucle desaparece en tiempo de compilación: el programa terminado contiene las comprobaciones desenrolladas para los tres campos, y nada que mire metadatos en tiempo de ejecución.

Los tipos suma exponen sus variantes de la misma forma:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

Los métodos también se pueden reflejar. `$method()` llama al método que el bucle está mirando en ese momento:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### Sobrecarga de operadores

V es deliberadamente conservador con la sobrecarga de operadores, pero la permite para una lista corta de operadores en tipos definidos por el usuario. Un operador es un método cuyo nombre es el operador:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

Definir `+` también genera `+=`, y definir `==` y `<` genera `!=`, `>`, `<=` y `>=` - por eso esos cuatro no se pueden escribir tú mismo:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

El indexado se sobrecarga con `[]`, y la asignación a través de un índice con `[]=`:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `@[if debug]` sobre una función que devuelve un valor | Error de compilación: only functions that do NOT return values can have `@[if debug]` tags | Devuelve por un parámetro, o mueve `$if` al cuerpo |
| `$for x in some_array` | El cuerpo nunca se ejecuta en silencio - `$for` no es un bucle de tiempo de ejecución | Usa un `for` normal para arrays |
| `println('${u.$(field.name)}')` | Error de parseo: unexpected token `${`, expecting name | Léelo en una local: `value := u.$(field.name)` |
| Definir `>` o `!=` | Error de compilación: se generan automáticamente a partir de `==` y `<` | Define `==` y `<` en su lugar |
| Llamar una función `@[unsafe]` fuera de `unsafe` | Advertencia: must be called from an `unsafe` block | Envuelve la llamada en `unsafe { }` |
| `$if sizeof(int) == 1` | Error de compilación: cannot evaluate the condition at compile time | Usa un `if` en tiempo de ejecución, o `$compile_error` dentro de un `$if` soportado |

## Referencia

### Atributos

| Atributo | Efecto |
|---|---|
| `@[deprecated]` | Advierte donde se usa la declaración |
| `@[deprecated: 'reason']` | Lo mismo, con el motivo en la advertencia |
| `@[inline]` / `@[noinline]` | Pide al compilador de C que incruste (o no incruste) una función |
| `@[unsafe]` | Marca una función insegura; se advierte a los llamadores fuera de `unsafe` |
| `@[if flag]` | Compila la declaración solo cuando `flag` se cumple; las funciones no deben devolver nada |
| `@[direct_array_access]` | Confía en los índices de array del programador en la función, saltando la comprobación de límites |
| `@[heap]` | Asigna siempre el struct en el heap (consulta [Capítulo 18](ch18-memory-management.md)) |
| `@[packed]` | Empaqueta los campos del struct sin relleno (consulta [Capítulo 18](ch18-memory-management.md)) |

### Formas en tiempo de compilación

| Forma | Significado |
|---|---|
| `$if cond { } $else { }` | Compila solo la rama que coincide |
| `$if flag ? { }` | Rama según una bandera `-d` |
| `$if cond { a } $else { b }` | Lo mismo, como expresión |
| `$for field in T.fields` | Desenrolla sobre campos de struct |
| `$for e in T.values` | Desenrolla sobre valores de enum |
| `$for v in T.variants` | Desenrolla sobre variantes de tipo suma |
| `$for m in T.methods` | Desenrolla sobre métodos |
| `$for a in T.attributes` | Desenrolla sobre atributos de declaración |
| `$for part in 'a/b'.split('/')` | Desenrolla sobre un split de string en tiempo de compilación |
| `$d('name', default)` | Lee el valor de `-d name=value` |
| `$(field.name)` | Accede a un campo por su nombre reflejado |
| `$method(args)` | Llama un método por su nombre reflejado |
| `$embed_file(path)` | Incrusta un archivo en el ejecutable en tiempo de compilación |
| `$compile_error('msg')` / `$compile_warn('msg')` | Detiene / advierte la compilación |

### Condiciones de `$if`

| Condición | Verdadera cuando |
|---|---|
| `windows`, `linux`, `macos` | Se compila para ese SO |
| `x64` | Se compila para un objetivo de 64 bits |
| `debug` | Se compiló con `-g` |
| `test` | Lo compiló `v test` |
| `prealloc` | Se compiló con `-prealloc` |
| `autofree` | Se compiló con `-autofree` |
| `ownership` | Se compiló con `-ownership` |
| `gcboehm` | Se usa el recolector de Boehm |
| `vgc` | Se usa el recolector propio de V |
| `myflag ?` | Se compiló con `-d myflag` |

### Operadores que puedes sobrecargar

| Operador | Forma de método | Notas |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | La asignación compuesta se genera |
| `< ==` | `fn (a T) < (b T) bool` | Generan `> <= >=` y `!=` |
| `[]` | `fn (a T) [] (i int) E` | Lectura por índice |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Escritura por índice |

## Ejercicios

1. Escribe un wrapper `@[deprecated: 'use area2']` alrededor de una función, llámalo, y lee la advertencia.
2. Escribe `fn sum[T](values []T) T` que solo compile para `T` numérico usando `$if T is int { ... } $else $if T is f64 { ... }`.
3. Añade un método `validate` que use `$for field in Config.fields` para rechazar strings vacíos, y un atributo `@[json: 'name']` en un campo que el bucle imprima.

## Siguiente

[Capítulo 18: Gestión de Memoria](ch18-memory-management.md)
