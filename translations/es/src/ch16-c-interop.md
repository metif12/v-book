# Capítulo 16: Interoperabilidad con C

V compila a C, y eso hace la interoperabilidad con C inusualmente directa: incluyes una cabecera C, redeclaras las funciones que necesitas en el lado V, y las llamas. La misma puerta gira en ambos sentidos - una función V marcada `@[export]` se puede enlazar desde C. Este capítulo cubre llamar a C, ser llamado desde C, y las reglas de tipos y memoria que deciden si la frontera es segura.

Mantén las llamadas `C.` en archivos llamados `foo.c.v` cuando puedas: el sufijo le dice al compilador (y a los lectores) que el archivo es específico del backend, y permite que `-Wimpure-v` señale la interoperabilidad que se escapó a código ordinario.

## Lo básico

### Llamar una función C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

Tres líneas hacen el trabajo:

- `#include <math.h>` se pega en el C generado, así que el compilador de C ve la declaración real.
- `fn C.sqrt(f64) f64` redeclara justo la función que llamas, con tipos de V. V no parsea la cabecera, así que no sabe nada de `sqrt` hasta que escribes esta línea. No necesita cuerpo - la implementación vive en la biblioteca C.
- `#flag linux -lm` pasa `-lm` al enlazador de C solo en Linux, donde `sqrt` vive en la biblioteca matemática. En Windows la línea se ignora y el programa igual se compila.

Los nombres de parámetro son opcionales en una declaración `C.`; solo importan los tipos.

### Literales de string C

Las funciones C que reciben texto normalmente reciben un `char*`. En V, escribe un literal de string C con `c'...'` - es un string C terminado en cero, no un string de V:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` es un puntero a bytes crudos - el tipo que acepta `puts` para su argumento de string C. `c'...'` **no** interpola, a diferencia de los strings ordinarios de V:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

Imprime el texto literal `hello ${name}`. Construye el string en el lado V primero, luego pasa su representación C.

### Pasar strings de V a C

Un string de V termina en cero, y su campo `str` es el `char*` subyacente. Declara el parámetro como `charptr` (o `&char`) y pasa `s.str`:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` coincide con el `size_t` de C para el valor de retorno. El string de V debe seguir vivo mientras C usa el puntero - lo que aquí está garantizado, porque la llamada retorna antes de que `s` salga de ámbito.

En el otro sentido, `cstring_to_vstring` copia un string C en un string de V. Es inseguro porque V no puede comprobar que el puntero sea válido o esté terminado:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

### Funciones C variádicas

`printf` y su familia reciben un formato más un número variable de argumentos. V las declara como `...voidptr`, y el parámetro de formato como `const_format &char` para no perder el `const`:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Pasa `name.str` para un string de V y el valor mismo para números. El compilador de C no puede comprobar el formato contra los argumentos - un especificador `%` equivocado es comportamiento indefinido, no un error de V.

### Callbacks

Una función C que recibe un puntero a función acepta una función V con firma coincidente. `atexit` es el ejemplo más pequeño:

```v
#include <stdio.h>
#include <stdlib.h>

fn C.atexit(fn ())

fn goodbye() {
	println('goodbye from V')
}

fn main() {
	C.atexit(goodbye)
	println('main ends')
}
```
```output
main ends
goodbye from V
```

El caso más interesante es `qsort`, donde C llama tu función de comparación muchas veces:

```v
#include <stdlib.h>

fn C.qsort(base voidptr, nmemb uint, size uint, compar fn (const_a voidptr, const_b voidptr) int)

fn compare(a voidptr, b voidptr) int {
	va := unsafe { &int(a) }
	vb := unsafe { &int(b) }
	return *va - *vb
}

fn main() {
	mut nums := [3, 1, 2]
	C.qsort(nums.data, nums.len, sizeof(int), compare)
	println(nums)
}
```
```output
[1, 2, 3]
```

El callback recibe punteros sin tipo, así que los convierte de vuelta a `&int` dentro de `unsafe`. `nums.data` es el buffer del array, `nums.len` su longitud, y `sizeof(int)` el tamaño de elemento - los tres son lo que espera `qsort`.

### Llamar a V desde C

Marca las funciones que C debe ver con `@[export: 'name']`:

```v no_run
@[export: 'v_add']
fn add(a int, b int) int {
	return a + b
}
```

Compílala como biblioteca compartida:

```bash
v -shared -o libvmath.so mylib.v
```

En el lado C, el símbolo exportado es `v_add`:

```c
#include <stdio.h>

// V's int is 64-bit on 64-bit targets: match it with long long.
extern long long v_add(long long a, long long b);

int main() {
	printf("%lld\n", v_add(2, 3));
	return 0;
}
```

```bash
gcc main.c libvmath.so -o main
```

Solo las funciones `@[export]` son visibles en la biblioteca - una función V simple no lo es. Si el lado C forma parte de una compilación más grande, también puedes pedir a V el código C y compilarlo tú:

```bash
v -o out.c mylib.v
```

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

## Siguiente

[Capítulo 17: Características Avanzadas](ch17-advanced-features.md)
