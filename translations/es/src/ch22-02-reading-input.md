# Leer la entrada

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
