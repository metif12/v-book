# Capítulo 22: Proyecto de I/O: Construyendo una Herramienta CLI

Una herramienta de línea de comandos es la forma útil más pequeña de un programa real: lee argumentos, abre archivos, maneja errores, escribe salida, y devuelve un código de salida con el que la shell puede actuar. Este capítulo construye una - `wordcount`, un pequeño clon de `wc` - y la usa para practicar todo lo de los capítulos anteriores a la vez.

La herramienta terminada cuenta líneas, palabras y caracteres en archivos o en la entrada estándar, acepta las banderas `-l`, `-w` y `-c`, sigue adelante cuando falta un archivo, y sale con código distinto de cero cuando algo falló. Cada pieza se muestra como un programa completo, así que puedes ejecutar cada una mientras lees.

## En este capítulo

- [El proyecto](ch22-01-the-project.md)
- [Leer la entrada](ch22-02-reading-input.md)
- [Contar y varios archivos](ch22-03-counting-and-multiple-files.md)
- [Flags y la herramienta completa](ch22-04-flags-and-the-complete-tool.md)
- [Probar la herramienta](ch22-05-testing-the-tool.md)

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

A continuación, [Capítulo 11: Características Funcionales](ch11-functional-features.md) pasa al lado funcional de V.
