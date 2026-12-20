# Capítulo 15: Interoperabilidad con C

V compila a C, y eso hace la interoperabilidad con C inusualmente directa: incluyes una cabecera C, redeclaras las funciones que necesitas en el lado V, y las llamas. La misma puerta gira en ambos sentidos - una función V marcada `@[export]` se puede enlazar desde C. Este capítulo cubre llamar a C, ser llamado desde C, y las reglas de tipos y memoria que deciden si la frontera es segura.

Mantén las llamadas `C.` en archivos llamados `foo.c.v` cuando puedas: el sufijo le dice al compilador (y a los lectores) que el archivo es específico del backend, y permite que `-Wimpure-v` señale la interoperabilidad que se escapó a código ordinario.


## En este capítulo

- [Llamar a C](ch15-01-calling-c.md)
- [Callbacks](ch15-02-callbacks.md)
- [Llamar a V desde C](ch15-03-calling-v-from-c.md)
- [Ensamblador en línea](ch15-04-inline-assembly.md)

## Profundizando

### Structs C

Un struct C se redeclara como `struct C.Name`. Solo necesitas los campos que usas, pero sus tipos y orden deben coincidir con la definición C. El `int` de C es de 32 bits, así que el tipo del campo es `i32` - el `int` propio de V es de 64 bits en un objetivo de 64 bits:

```v
#include <time.h>

struct C.tm {
	tm_sec  i32
	tm_min  i32
	tm_hour i32
	tm_mday i32
	tm_mon  i32
	tm_year i32
}

fn C.gmtime(&i64) &C.tm

fn main() {
	t := i64(0)
	tm := C.gmtime(&t)
	println('${tm.tm_year + 1900}-${tm.tm_mon + 1}-${tm.tm_mday}')
}
```
```output
1970-1-1
```

La época es una marca de tiempo fija, así que la salida no depende de la fecha de hoy. `C.gmtime` devuelve un puntero, y V desreferencia los campos automáticamente.

Cuando el tipo C es un typedef de un struct anónimo, añade `@[typedef]`. Un handle opaco como `FILE` solo necesita el nombre - sin campos - porque el puntero es todo lo que V toca:

```v ignore
#include <stdio.h>

@[typedef]
struct C.FILE {}

fn C.fopen(const_filename &char, const_mode &char) &C.FILE
fn C.fclose(stream &C.FILE) int
```

### Directivas y banderas

| Directiva | Efecto |
|---|---|
| `#include "file.h"` | Pega una cabecera en el C generado |
| `#include <file.h>` | Lo mismo, para cabeceras del sistema |
| `#flag -lm` | Pasa una bandera al compilador/enlazador de C |
| `#flag -I/path` | Añade un directorio de inclusión |
| `#flag -L/path` | Añade un directorio de bibliotecas |
| `#flag linux -lm` | Aplica la bandera solo al compilar para Linux |

Cada bandera va en su propia línea. `#include` solo afecta al lado C: V sigue necesitando las declaraciones `fn C.` para todo lo que llamas.

### Tipos a través de la frontera

| C | V |
|---|---|
| `int` (campo de struct) | `i32` |
| `int` (firma de función) | `int` |
| `unsigned` / `size_t` | `uint` |
| `float` / `double` | `f32` / `f64` |
| `char*` | `charptr` o `&char` |
| `const char*` | `const_name &char` |
| `void*` | `voidptr` |
| `T*` | `&T` |
| puntero a función | `fn (...) ...` |

`C.int` no es un tipo que puedas usar en expresiones V - `C.int(42)` es un error sobre una función C desconocida. Usa los tipos propios de V; el mapeo de arriba es lo que verá el lado C.

### `unsafe` y memoria

Las conversiones de punteros y la lectura a través de un puntero C necesitan `unsafe`:

```v ignore
raw := voidptr(0)
ip := unsafe { &int(raw) }   // treat a voidptr as &int
val := unsafe { *ip }        // read through it
```

Las reglas que mantienen esto sólido:

- Un puntero pasado a C debe seguir válido todo el tiempo que C lo use. No dejes que el valor V propietario salga de ámbito, y no dejes que el GC lo mueva.
- Un puntero C guardado en V no debe sobrevivir al objeto C al que apunta.
- Mantén cada bloque `unsafe` pequeño y comenta por qué la conversión es válida.

### Traducir C a V

`v translate` convierte código C a V:

```bash
v translate myheader.h
```

Se apoya en la herramienta externa C2V, que V descarga en `~/.vmodules/c2v` la primera vez. El resultado es un punto de partida: el código traducido a menudo necesita limpieza, y los tipos específicos de V (`string` en lugar de `char*`) hay que adoptarlos a mano.

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `C.int(42)` | Error de compilación: función C desconocida | Usa `i32(42)` o `int(42)` |
| `c'hello ${name}'` | El texto se toma literalmente | Construye un string V, pasa `.str` |
| Sin declaración `fn C.` | Error de compilación: función desconocida | Declara la función C con tipos de V |
| Falta `#include` | Un error del compilador de C, no de V | Añade la cabecera |
| Falta `-lm` en Linux | Error del enlazador para `sqrt`, `sin`, ... | `#flag linux -lm` |
| Campo `int` en un struct C redeclarado | Tamaño y disposición equivocados en 64 bits | Usa `i32` |
| Leer un puntero C después de que su dueño murió | Comportamiento indefinido | Mantén vivo al dueño |
| `cstring_to_vstring(p)` fuera de `unsafe` | Advertencia del compilador sobre una llamada insegura | Envuélvela en `unsafe { }` |

## Referencia

| Forma | Significado |
|---|---|
| `#include <x.h>` | Incluye una cabecera C |
| `#flag -lm` | Pasa una bandera de compilador/enlazador |
| `fn C.name(args) ret` | Declara una función C |
| `c'text'` | Literal de string C (sin interpolación) |
| `s.str` | El `char*` detrás de un string V |
| `unsafe { cstring_to_vstring(p) }` | Copia un string C a un string V |
| `struct C.Name { ... }` | Redeclara un struct C |
| `@[typedef] struct C.Name {}` | Redeclara un struct C typedef'd |
| `@[export: 'name']` | Exporta una función V a C |
| `voidptr` / `byteptr` / `charptr` | Punteros sin tipo / de bytes / de texto |
| `v -shared -o lib.so file.v` | Compila una biblioteca compartida |
| `v -o out.c file.v` | Emite C en lugar de compilar |
| `v translate file.c` | Traduce C a V (necesita C2V) |

## Ejercicios

1. Declara y llama el `abs` de C de `<stdlib.h>` para un `int`, luego el `fabs` de C de `<math.h>` para un `f64`.
2. Escribe una función V `fn clamp(x int, lo int, hi int) int`, expórtala como `v_clamp`, y compílala como biblioteca compartida. Comprueba el símbolo con `objdump -p lib.dll | findstr v_clamp` (o `nm` en Unix).
3. Ordena un array de strings en C con `qsort` y un callback V. Pista: los elementos son punteros `&char`, y el callback compara dos valores `&&char` con `C.strcmp`.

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

[Capítulo 16: Pruebas](ch16-testing.md)
