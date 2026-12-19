# Counting and Multiple Files

Наивная версия неверна в двух интересных отношениях. `split('\n')` считает одну
лишнюю строку для файла, оканчивающегося переводом строки, а `split(' ')` считает каждую
серию из двух пробелов пустым словом:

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

`split_into_lines()` делит по окончаниям строк и не придумывает пустую последнюю
строку. `fields()` делит по любой серии пробельных символов - пробелов, табов, переводов строк.
`len` у строки - это поле: число байтов.

Оберните счётчики в структуру, чтобы остальная программа могла передавать их
одним значением:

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

`replace` нормализует окончания строк Windows перед подсчётом. Это не
косметика: `split_into_lines()` убирает `\r`, а `fields()` нет, поэтому у
файла с CRLF к концу каждого слова прилип бы `\r`.

## Шаг 4: много файлов и ошибки, которые не останавливают запуск

Цикл `for` плюс `continue` в блоке `or` даёт обычное поведение CLI:
сообщить о плохом файле и продолжить с хорошими:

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

`exit(1)` был бы продакшен-выбором для ошибки, но выход посередине пропустил бы
оставшиеся файлы, поэтому инструмент запоминает сбой и
выходит в конце.

## Шаг 5: stdin и коды выхода

Без аргументов-файлов Unix-фильтр читает стандартный ввод.
`os.get_raw_stdin()` возвращает сырые байты; `bytestr()` превращает их в
строку. Блок помечен `v no_run`, потому что он ждёт конца ввода - запускайте его
через конвейер, а не интерактивно:

```v no_run
import os

fn main() {
	data := os.get_raw_stdin()
	text := data.bytestr()
	println(text.fields().len)
}
```

Подойдёт ввод из конвейера, например `echo 'one two' | wordcount`. Заметьте, что
`get_raw_stdin` ждёт окончания ввода - он предназначен для конвейеров и
перенаправлений, а не для приглашения. Для интерактивного вопроса существует
`os.input('name? ')`.

Коды выхода - способ CLI сообщить об успехе оболочке. `exit(0)` означает
успех, любое ненулевое значение - неудачу, и оболочка видит это число:
`exit(3)` в программе на V делает `$LASTEXITCODE` (PowerShell) или `$?` (sh) равным 3.
Код после `exit` недостижим, и компилятор об этом предупреждает.
