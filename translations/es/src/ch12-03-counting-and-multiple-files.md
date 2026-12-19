# Counting and Multiple Files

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

## Paso 4: muchos archivos, y errores que no detienen la ejecución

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

## Paso 5: stdin y códigos de salida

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
