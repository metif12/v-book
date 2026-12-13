# Apéndice E: Referencia de Interoperabilidad entre V y C

V compila a través de C, así que hablar con C es directo: incluye la cabecera, declara la función, y V genera la llamada. Este apéndice es la referencia rápida; el recorrido guiado es [Capítulo 16: Interoperabilidad con C](ch16-c-interop.md).

Una convención que vale la pena seguir desde el primer día: mantén las llamadas `C.` en archivos llamados `foo.c.v` (y las llamadas `JS.` en `foo.js.v`). Así el compilador sabe qué código es específico del backend, y `-Wimpure-v` puede señalar una llamada de interoperabilidad que se escapó a código ordinario.

## Incluir cabeceras y pasar banderas

```v ignore
#include "myheader.h"
#flag -lm
#flag -I/path/to/include
#flag -L/path/to/lib
```

`#include` pega la cabecera C en el C generado. `#flag` pasa una bandera al compilador de C para este módulo - bibliotecas (`-l`), rutas de inclusión (`-I`) y rutas de bibliotecas (`-L`).

## Declarar funciones C

Una función C se declara como una función V con `C.` en su nombre y sin cuerpo:

```v ignore
fn C.my_c_function(int) int
fn C.sqrt(f64) f64
```

Aquí hay una que se ejecuta:

```v
#flag -lm
#include "math.h"

fn C.sqrt(f64) f64

fn main() {
    println(C.sqrt(16.0))
}
```
```output
4.0
```

## Tipos a través de la frontera

| C | V |
|---|---|
| `int` | `int` |
| `float` | `f32` |
| `double` | `f64` |
| `void*` | `voidptr` |
| `T*` | `&T` |

Los literales de string C se escriben `c'text'`.

## Exportar funciones V a C

```v ignore
@[export: 'my_v_function']
fn my_v_function(x int) int {
	return x * 2
}
```

El lado C ve una función llamada `my_v_function`.

## Reglas de memoria

- Un puntero V entregado a C no debe liberarse ni moverse mientras C lo tenga.
- C no debe conservar el puntero después de que el objeto V salga de ámbito.
- Mantén cada bloque `unsafe` lo más pequeño posible, con un comentario que diga por qué es sólido.

## Compilar

```bash
v main.v                      # default C backend
v -cc gcc main.v              # choose the C compiler
v -cflags "-O2" main.v        # extra C compiler flags
v -shared -o libmylib.so mylib.v   # build a shared library
```

## Referencia

| Forma | Significado |
|---|---|
| `#include "x.h"` | Incluye una cabecera C |
| `#flag -lm` | Pasa una bandera al compilador de C |
| `fn C.f(int) int` | Declara una función C |
| `c'text'` | Literal de string C |
| `@[export: 'name']` | Exporta una función V bajo un nombre C |
| `voidptr` | Puntero C sin tipo |
| `unsafe { ... }` | Trabajo con punteros que el compilador no puede comprobar |

## Siguiente

[Apéndice F: Traducciones](appendix-f-translations.md)
