# Flags e a ferramenta completa

Ferramentas reais leem opções além de caminhos. Um `match` sobre cada argumento é
suficiente para uma ferramenta pequena:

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

A biblioteca padrão também traz um módulo `flag` para parsers estilo GNU; vale
usar quando a lista de opções crescer além de um punhado.

## Passo 7: a ferramenta completa

Juntando as peças - argumentos, arquivos ou stdin, relato de erros e
um código de saída:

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

Este bloco é marcado `v no_run` porque ele lê stdin quando iniciado sem
argumentos - executá-lo em um harness de teste esperaria entrada para sempre. Ele
ainda é compilado pela CI, e você pode rodá-lo:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` escreve na saída de erro, então linhas de erro nunca se misturam com as contagens
na saída padrão - as contagens continuam pipeáveis.
