# Глава 12: Проект ввода-вывода: создание CLI-инструмента

Инструмент командной строки - самая маленькая полезная форма настоящей программы: он читает
аргументы, открывает файлы, обрабатывает ошибки, пишет вывод и возвращает код
выхода, с которым оболочка может что-то сделать. Эта глава строит один такой - `wordcount`,
небольшой клон `wc` - и использует его, чтобы разом попрактиковать всё из предыдущих глав.

Готовый инструмент считает строки, слова и символы в файлах или на стандартном
вводе, принимает флаги `-l`, `-w` и `-c`, продолжает работу, когда один файл
отсутствует, и завершается с ненулевым кодом, когда что-то упало. Каждая часть показана как
завершённая программа, так что каждую можно запустить по ходу чтения.

## Что мы строим

```
wordcount/
  v.mod
  main.v
```

Для инструмента такого размера достаточно одного файла. `main.v` содержит логику подсчёта,
разбор аргументов и `fn main`; файл тестов появится рядом позже.

## Настройка проекта

`v init` создаёт файл модуля и hello-world `main.v`:

```bash
mkdir wordcount
cd wordcount
v init
```

Он записывает `v.mod` с именем проекта и `main.v`, который печатает
`Hello World!`. Дальше мы заменяем `main.v` своим кодом и запускаем его
через `v run .`.

## Основы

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

### Шаг 3: считаем строки, слова и символы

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

### Шаг 4: много файлов и ошибки, которые не останавливают запуск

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

### Шаг 5: stdin и коды выхода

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

### Шаг 6: флаги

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

### Шаг 7: готовый инструмент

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

## Тестирование кода подсчёта

`assert` - это весь фреймворк тестирования для небольшой функции:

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

В проекте каждая функция `test_` живёт в файле `_test.v`, и их запускает `v test .`:

```v ignore
module main

fn test_word_count() {
	assert word_count('one two three') == 3
	assert word_count('  spaced   out  ') == 2
	assert word_count('') == 0
}
```

Здесь важны две детали. Файл тестов должен объявить `module main`, чтобы видеть
функции из соседних файлов в этой версии V - без объявления
`v test .` сообщает `unknown function: word_count`. И у файла тестов нет
`fn main`; среду запуска предоставляет `v test`.

```bash
v test .
```

## Глубже

**Байты - не символы.** `text.len` считает байты UTF-8, поэтому `'héllo'` -
это 6 байтов, но 5 символов. `len_utf8()` считает кодовые точки:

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

Для клона `wc -c` байты верны; для «символов» в интерфейсе используйте
`len_utf8()`. Ни то, ни другое не считает кластеры графем - эмодзи с модификатором
тона кожи - это несколько кодовых точек, поэтому и существует `graphemes()`.

**Окончания строк.** `split_into_lines()` принимает `\n`, `\r\n` и `\r` и
отбрасывает терминатор. `fields()` считает пробелом только пробел, таб и перевод строки,
поэтому случайный `\r` остаётся приклеенным к слову. Нормализуйте заранее.

**Потоковое чтение большого файла.** `os.read_file` загружает весь файл в память.
Для многогигабайтного лога читайте по буферу за раз:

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

`read` заполняет буфер и возвращает, сколько байтов прочитал; `0` означает конец
файла. Та же программа может считать строки, просматривая буфер в поисках `\n`,
никогда не держа весь файл.

**Чтение строк.** Когда единица - строка, `os.read_lines` - короткая
форма: она убирает терминаторы строк:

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

## Частые ошибки

| Ошибка | Что происходит | Исправление |
|---|---|---|
| `text.split('\n').len` | Считает одну лишнюю строку, когда файл оканчивается переводом строки | `text.split_into_lines().len` |
| `text.split(' ').len` | Считает пустые слова при повторных пробелах, табах и переводах строк | `text.fields().len` |
| `os.read_file(path)` без обработчика | Ошибка компиляции: `os.read_file() returns !string, so it should have either an or {} block, or ! at the end` | Добавьте `or { ... }` или `!` |
| `fn main() !` | Ошибка компиляции: `function main cannot return values` | Обрабатывайте ошибки внутри `main` или перенесите логику в помощник, возвращающий `!` |
| Код после `exit()` | Предупреждение: недостижимый код после вызова `@[noreturn]` | Удалите его или перестройте |
| Обработка ошибок в `defer` | Ошибка компиляции: распространение ошибки не разрешено внутри блоков `defer` | Обработайте ошибку там: `os.rm(path) or {}` |
| Файл `_test.v` не видит соседнюю функцию | `v test` сообщает `unknown function` | Объявите `module main` в обоих файлах или перенесите код в именованный модуль |

## Справочник

| API | Сигнатура (как используется) | Примечания |
|---|---|---|
| `os.args` | `[]string` | `[0]` - исполняемый файл |
| `os.read_file(path)` | `!string` | Весь файл в память |
| `os.read_lines(path)` | `![]string` | Терминаторы убраны |
| `os.write_file(path, text)` | `!` | Создаёт или усекает |
| `os.open(path)` | `!File` | Для потокового чтения |
| `os.get_raw_stdin()` | `[]u8` | Байты со стандартного ввода |
| `os.input(prompt)` | `string` | Интерактивная строка |
| `exit(code)` | noreturn | Статус завершения процесса |
| `eprintln(s)` | - | Стандартный поток ошибок |
| `text.split_into_lines()` | `[]string` | Обрабатывает `\n`, `\r\n`, `\r` |
| `text.fields()` | `[]string` | Делит по любому пробельному символу |
| `text.len` / `text.len_utf8()` | `int` | Байты / кодовые точки |

## Упражнения

1. Добавьте флаг `-L`, который печатает только длину самой длинной строки, используя
   `os.read_lines` и цикл.
2. Заставьте `wordcount` печатать строку по каждому файлу перед итогом, например
   `a.txt: 2 5 24`, и оставьте общий итог в конце.
3. Дайте инструменту флаг `--help`, который печатает использование и выходит с кодом
   `0`, а неверный флаг пусть завершается с кодом `2`.

Далее [Глава 13: Функциональные возможности](ch13-functional-features.md) обращается к
функциональной стороне V.
