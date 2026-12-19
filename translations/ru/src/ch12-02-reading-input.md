# Reading Input

### Шаг 1: читаем аргументы

`os.args` - список аргументов процесса. Индекс `0` - сам исполняемый файл,
поэтому аргументы пользователя начинаются с `1`:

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

Запустите без аргументов - получите строку использования. Запустите как
`wordcount notes.txt` - и `os.args[1]` равно `notes.txt`.

### Шаг 2: читаем файл

`os.read_file` возвращает `!string`: либо содержимое файла, либо ошибку.
Вы обязаны обработать result - V отказывается компилировать вызов, ошибка которого
проигнорирована:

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

Блок `or { ... }` выполняется только при сбое, и `err` - значение ошибки
внутри него. `panic(err)` останавливает программу и печатает сообщение; настоящий CLI
вместо этого печатает дружелюбную строку и выходит, что делает шаг 5.
