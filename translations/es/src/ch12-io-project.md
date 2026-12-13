# Capítulo 12: Proyecto de I/O: Construyendo una Herramienta CLI

Una herramienta de línea de comandos es la forma útil más pequeña de un programa real: lee argumentos, abre archivos, maneja errores, escribe salida, y devuelve un código de salida con el que la shell puede actuar. Este capítulo construye una - `wordcount`, un pequeño clon de `wc` - y la usa para practicar todo lo de los capítulos anteriores a la vez.

La herramienta terminada cuenta líneas, palabras y caracteres en archivos o en la entrada estándar, acepta las banderas `-l`, `-w` y `-c`, sigue adelante cuando falta un archivo, y sale con código distinto de cero cuando algo falló. Cada pieza se muestra como un programa completo, así que puedes ejecutar cada una mientras lees.

## Qué estamos construyendo

```
wordcount/
  v.mod
  main.v
```

Un archivo basta para una herramienta de este tamaño. `main.v` contiene la lógica de conteo, el parser de argumentos y `fn main`; un archivo de pruebas se sienta al lado más tarde.

## Configuración del proyecto

`v init` crea el archivo de módulo y un `main.v` de hello-world:

```bash
mkdir wordcount
cd wordcount
v init
```

Escribe un `v.mod` con el nombre del proyecto, y un `main.v` que imprime `Hello World!`. De aquí en adelante reemplazamos `main.v` con nuestro propio código y lo ejecutamos con `v run .`.

## Lo básico

### Paso 1: leer los argumentos

`os.args` es la lista de argumentos del proceso. El índice `0` es el ejecutable mismo, así que los argumentos del usuario empiezan en `1`:

```v
import os

fn main() {
	if os.args.len < 2 {
		println('usage: wordcount <file>')
		return
	}
	println('counting ${os.args[1]}')
}
```
```output
usage: wordcount <file>
```

Ejecuta sin argumentos y obtienes la línea de uso. Ejecuta como `wordcount notes.txt` y `os.args[1]` es `notes.txt`.

### Paso 2: leer un archivo

`os.read_file` devuelve un `!string`: o el contenido del archivo o un error. Debes manejar el resultado - V se niega a compilar una llamada cuyo error se ignora:

```v
import os

fn main() {
	path := 'sample.txt'
	os.write_file(path, 'the quick brown fox\njumps over the lazy dog\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	println(text)
}
```
```output
the quick brown fox
jumps over the lazy dog
```

El bloque `or { ... }` se ejecuta solo en caso de fallo, y `err` es el valor del error dentro de él. `panic(err)` detiene el programa e imprime el mensaje; una CLI real imprime una línea amable y sale, que es lo que hace el paso 5.

### Paso 3: contar líneas, palabras y caracteres

La versión ingenua está mal de dos formas interesantes. `split('\n')` cuenta una línea extra para un archivo que termina en salto de línea, y `split(' ')` trata cada secuencia de dos espacios como una palabra vacía:

```v
fn main() {
	text := 'the quick brown fox\njumps over the lazy dog\n'
	println(text.split('\n').len)
	println(text.split_into_lines().len)
	println(text.split(' ').len)
	println(text.fields().len)
	println(text.len)
}
```
```output
3
2
8
9
44
```

`split_into_lines()` divide por finales de línea y no inventa una última línea vacía. `fields()` divide por cualquier secuencia de espacios en blanco - espacios, tabulaciones, saltos de línea. `len` sobre un string es un campo: el número de bytes.

Envuelve los contadores en un struct para que el resto del programa pueda pasarlos como un solo valor:

```v
struct Stats {
mut:
	lines int
	words int
	chars int
}

fn count(text string) Stats {
	normalized := text.replace('\r\n', '\n')
	return Stats{
		lines: normalized.split_into_lines().len
		words: normalized.fields().len
		chars: text.len
	}
}

fn main() {
	s := count('one two\nthree\n')
	println('${s.lines} ${s.words} ${s.chars}')
}
```
```output
2 3 14
```

El `replace` normaliza los finales de línea de Windows antes de contar. No es cosmético: `split_into_lines()` quita el `\r`, pero `fields()` no, así que un archivo CRLF dejaría un `\r` pegado al final de cada palabra.

### Paso 4: muchos archivos, y errores que no detienen la ejecución

Un bucle `for` más `continue` en el bloque `or` da el comportamiento habitual de CLI: informa el archivo malo, conserva los buenos:

```v
import os

fn main() {
	os.write_file('a.txt', 'one two\nthree\n') or { panic(err) }
	for path in ['a.txt', 'missing.txt'] {
		text := os.read_file(path) or {
			println('cannot read ${path}')
			continue
		}
		println('${path}: ${text.len} bytes')
	}
}
```
```output
a.txt: 14 bytes
cannot read missing.txt
```

`exit(1)` sería la elección de producción para el error, pero salir en medio se saltaría los archivos restantes, así que la herramienta registra el fallo y sale al final.

### Paso 5: stdin y códigos de salida

Sin argumentos de archivo, un filtro Unix lee la entrada estándar. `os.get_raw_stdin()` devuelve los bytes crudos; `bytestr()` los convierte en string. El bloque es `v no_run` porque espera a que termine la entrada - ejecútalo con una tubería, no interactivamente:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Entrada por tubería como `echo 'one two' | wordcount` lo alimenta. Nota que `get_raw_stdin` espera a que la entrada termine - está pensado para tuberías y redirecciones, no para un prompt. Para una pregunta interactiva existe `os.input('name? ')`.

Los códigos de salida son cómo una CLI informa éxito a la shell. `exit(0)` significa éxito, cualquier valor distinto de cero significa fallo, y la shell ve el número: `exit(3)` en un programa V hace que `$LASTEXITCODE` (PowerShell) o `$?` (sh) sea 3. El código después de `exit` es inalcanzable, y el compilador lo advierte.

### Paso 6: banderas

Las herramientas reales leen opciones además de rutas. Un `match` sobre cada argumento basta para una herramienta pequeña:

```v
struct Options {
mut:
	lines bool
	words bool
	chars bool
	files []string
}

fn parse(args []string) Options {
	mut o := Options{}
	for a in args {
		match a {
			'-l' { o.lines = true }
			'-w' { o.words = true }
			'-c' { o.chars = true }
			else { o.files << a }
		}
	}
	return o
}

fn main() {
	o := parse(['-l', 'a.txt', '-c'])
	println('${o.lines} ${o.words} ${o.chars} ${o.files}')
}
```
```output
true false true ['a.txt']
```

La biblioteca estándar también incluye un módulo `flag` para parsers estilo GNU; vale la pena usarlo cuando la lista de opciones crece más allá de un puñado.

### Paso 7: la herramienta completa

Juntando las piezas - argumentos, archivos o stdin, informe de errores y un código de salida:

```v no_run
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn (mut s Stats) add(text string) {
	normalized := text.replace('\r\n', '\n')
	s.lines += normalized.split_into_lines().len
	s.words += normalized.fields().len
	s.chars += text.len
}

fn count_file(path string, mut total Stats) ! {
	text := os.read_file(path)!
	total.add(text)
}

fn main() {
	paths := os.args[1..]
	mut total := Stats{}
	if paths.len == 0 {
		total.add(os.get_raw_stdin().bytestr())
	} else {
		mut failed := false
		for path in paths {
			count_file(path, mut total) or {
				eprintln('wordcount: ${err}')
				failed = true
				continue
			}
		}
		if failed {
			exit(1)
		}
	}
	println('${total.lines} ${total.words} ${total.chars}')
}
```

Este bloque está marcado `v no_run` porque lee stdin cuando se inicia sin argumentos - ejecutarlo en un arnés de pruebas esperaría entrada para siempre. Aun así CI lo compila, y puedes ejecutarlo tú mismo:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` escribe a la salida de error, así que las líneas de error nunca se mezclan con los conteos de la salida estándar - los conteos siguen siendo aptos para tuberías.

## Probar el código de conteo

`assert` es todo el framework de pruebas para una función pequeña:

```v
fn word_count(text string) int {
	return text.fields().len
}

fn main() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
	println('assertions passed')
}
```
```output
assertions passed
```

En un proyecto, cada función `test_` vive en un archivo `_test.v` y `v test .` las ejecuta:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Dos detalles importan aquí. El archivo de prueba debe declarar `module main` para ver funciones de los archivos hermanos en esta versión de V - sin la declaración `v test .` informa `unknown function: word_count`. Y un archivo de prueba no tiene `fn main`; `v test` aporta el ejecutor.

```bash
v test .
```

## Profundizando

**Los bytes no son caracteres.** `text.len` cuenta bytes UTF-8, así que `'héllo'` son 6 bytes pero 5 caracteres. `len_utf8()` cuenta puntos de código:

```v
fn main() {
	s := 'héllo'
	println(s.len)
	println(s.len_utf8())
}
```
```output
6
5
```

Para un clon de `wc -c` los bytes son correctos; para "caracteres" en una UI, usa `len_utf8()`. Ninguno cuenta grupos de grafemas - un emoji con modificador de tono de piel son varios puntos de código - por eso existe `graphemes()`.

**Finales de línea.** `split_into_lines()` acepta `\n`, `\r\n` y `\r`, y descarta el terminador. `fields()` solo trata espacio, tabulación y salto de línea como espacios en blanco, así que un `\r` suelto queda pegado a una palabra. Normaliza temprano.

**Streamear un archivo grande.** `os.read_file` carga todo el archivo en memoria. Para un log de varios gigabytes, lee un buffer a la vez:

```v
import os

fn main() {
	path := 'data.txt'
	os.write_file(path, 'abcdefghij') or { panic(err) }
	mut f := os.open(path) or { panic(err) }
	mut total := 0
	mut buf := []u8{len: 4}
	for {
		n := f.read(mut buf) or { break }
		if n == 0 {
			break
		}
		total += n
	}
	f.close()
	println(total)
}
```
```output
10
```

`read` llena el buffer y devuelve cuántos bytes leyó; `0` significa fin de archivo. El mismo programa puede contar líneas escaneando el buffer en busca de `\n` sin llegar a tener el archivo entero.

**Leer líneas.** Cuando la línea es la unidad, `os.read_lines` es la forma corta - quita los terminadores de línea:

```v
import os

fn main() {
	os.write_file('lines.txt', 'alpha\nbeta\n') or { panic(err) }
	lines := os.read_lines('lines.txt') or { panic(err) }
	println(lines.len)
	println(lines[0])
}
```
```output
2
alpha
```

## Errores comunes

| Error | Qué pasa | Solución |
|---|---|---|
| `text.split('\n').len` | Cuenta una línea extra cuando el archivo termina en salto de línea | `text.split_into_lines().len` |
| `text.split(' ').len` | Cuenta palabras vacías por espacios repetidos, tabulaciones y saltos de línea | `text.fields().len` |
| `os.read_file(path)` sin manejador | Error de compilación: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Añade `or { ... }` o `!` |
| `fn main() !` | Error de compilación: `function main cannot return values` | Maneja los errores dentro de `main`, o mueve la lógica a un helper que devuelva `!` |
| Código después de `exit()` | Advertencia: unreachable code after a `@[noreturn]` call | Bórralo, o reestructura |
| Manejo de errores en `defer` | Error de compilación: error propagation not allowed inside `defer` blocks | Maneja el error ahí: `os.rm(path) or {}` |
| Un archivo `_test.v` no ve una función hermana | `v test` informa `unknown function` | Declara `module main` en ambos archivos, o mueve el código a un módulo con nombre |

## Referencia

| API | Firma (según uso) | Notas |
|---|---|---|
| `os.args` | `[]string` | `[0]` es el ejecutable |
| `os.read_file(path)` | `!string` | Todo el archivo en memoria |
| `os.read_lines(path)` | `![]string` | Terminadores descartados |
| `os.write_file(path, text)` | `!` | Crea o trunca |
| `os.open(path)` | `!File` | Para lecturas en streaming |
| `os.get_raw_stdin()` | `[]u8` | Bytes de la entrada estándar |
| `os.input(prompt)` | `string` | Línea interactiva |
| `exit(code)` | noreturn | Estado de salida del proceso |
| `eprintln(s)` | - | Salida de error |
| `text.split_into_lines()` | `[]string` | Maneja `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Divide por cualquier espacio en blanco |
| `text.len` / `text.len_utf8()` | `int` | Bytes / puntos de código |

## Ejercicios

1. Añade una bandera `-L` que imprima solo la longitud de la línea más larga, usando `os.read_lines` y un bucle.
2. Haz que `wordcount` imprima una línea por archivo antes del total, como `a.txt: 2 5 24`, y mantén el gran total al final.
3. Dale a la herramienta una bandera `--help` que imprima el uso y salga con código `0`, y haz que una bandera incorrecta salga con código `2`.

A continuación, [Capítulo 13: Características Funcionales](ch13-functional-features.md) pasa al lado funcional de V.
