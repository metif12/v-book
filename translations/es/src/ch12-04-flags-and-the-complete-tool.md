# Flags y la herramienta completa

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

## Paso 7: la herramienta completa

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
