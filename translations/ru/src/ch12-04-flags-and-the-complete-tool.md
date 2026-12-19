# Flags and the Complete Tool

Настоящие инструменты читают не только пути, но и опции. `match` по каждому аргументу
достаточно для небольшого инструмента:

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

Стандартная библиотека также поставляет модуль `flag` для парсеров в стиле GNU; его
стоит использовать, когда список опций перерастает несколько штук.

## Шаг 7: готовый инструмент

Собирая всё вместе - аргументы, файлы или stdin, сообщения об ошибках и
код выхода:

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

Этот блок помечен `v no_run`, потому что он читает stdin, когда запущен без
аргументов, - запуск в тестовой среде ждал бы ввода вечно. CI всё равно его компилирует,
и вы можете запустить его сами:

```bash
v run . notes.txt
echo 'one two' | v run .
```

`eprintln` пишет в стандартный поток ошибок, поэтому строки ошибок никогда не смешиваются со счётчиками
в стандартном выводе - счётчики остаются пригодными для конвейера.
