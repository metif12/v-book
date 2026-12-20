# Упражнения

Каждое упражнение называет главу, к которой относится. Попробуйте решить задачу до чтения решения - решение написано так, как его написали бы в той главе, и сравнение двух вариантов и есть суть.

## Начало работы

**1. Привет с изюминкой.** Напишите программу, которая печатает первый аргумент командной строки или `hello`, когда его нет. *(Глава 1)*

```v
import os

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'hello' }
	println(name)
	assert name in ['hello', 'world']
}
```
```output
hello
```

**2. Прямоугольник.** Напишите структуру `Rect` с `w` и `h` и методами `area() int` и `is_square() bool`. *(Глава 5)*

```v
struct Rect {
	w int
	h int
}

fn (r Rect) area() int {
	return r.w * r.h
}

fn (r Rect) is_square() bool {
	return r.w == r.h
}

fn main() {
	square := Rect{
		w: 3
		h: 3
	}
	wide := Rect{
		w: 4
		h: 2
	}
	assert square.is_square()
	assert !wide.is_square()
	assert wide.area() == 8
}
```

## Общие концепции

**3. FizzBuzz, один раз.** Напечатайте числа от 1 до 15, заменяя кратные 3 на `fizz`, кратные 5 на `buzz`, а кратные обоим - на `fizzbuzz`. *(Глава 3)*

```v
fn main() {
	mut out := []string{}
	for i in 1 .. 16 {
		out << if i % 15 == 0 {
			'fizzbuzz'
		} else if i % 3 == 0 {
			'fizz'
		} else if i % 5 == 0 {
			'buzz'
		} else {
			i.str()
		}
	}
	println(out.join(' '))
	assert out[2] == 'fizz'
	assert out[14] == 'fizzbuzz'
}
```
```output
1 2 fizz 4 buzz fizz 7 8 fizz buzz 11 fizz 13 14 fizzbuzz
```

**4. Подсчёт слов.** Напишите функцию, которая принимает предложение и возвращает словарь «слово → число», игнорируя регистр. *(Глава 8)*

```v
import strings

fn word_counts(sentence string) map[string]int {
	mut counts := map[string]int{}
	for word in sentence.split(' ') {
		key := word.trim_string_right('!').to_lower()
		if key != '' {
			counts[key]++
		}
	}
	return counts
}

fn main() {
	counts := word_counts('The cat the Cat!')
	assert counts['the'] == 2
	assert counts['cat'] == 2
	assert counts.len == 2
}
```

## Память

**9. Копия или разделение?** Предскажите каждую строку до запуска: изменит ли изменение копии оригинал? *(Глава 4)*

```v
struct Point {
mut:
	x int
}

fn main() {
	p := Point{x: 1}
	mut q := p
	q.x = 2
	println('${p.x} ${q.x}')
	mut arr := [1, 2]
	mut other := arr
	other[0] = 99
	println(arr)
	println(other)
}
```
```output
1 2
[99, 2]
[99, 2]
```

Структура - это значение: `q` - копия. Переменная массива - это заголовок, указывающий на общие данные: `other[0] = 99` видно и через `arr`.

## Модули и типы

**5. Светофор.** Смоделируйте светофор перечислением с методом, возвращающим следующее состояние, и методом, говорящим, безопасно ли переходить. *(Глава 6)*

```v
enum Light {
	red
	green
	amber
}

fn (l Light) next() Light {
	return match l {
		.red   { .green }
		.green { .amber }
		.amber { .red }
	}
}

fn (l Light) safe() bool {
	return l == .green
}

fn main() {
	mut l := Light.red
	assert !l.safe()
	l = l.next()
	assert l.safe()
	assert l.next() == .amber
}
```

**6. Связанный option.** Напишите функцию `?int`, возвращающую `none` для нечисловой строки, и вызовите её со значением по умолчанию. *(Глава 9)*

```v
fn parse(text string) ?int {
	if text.len == 0 {
		return none
	}
	for c in text {
		if c < `0` || c > `9` {
			return none
		}
	}
	return text.int()
}

fn main() {
	ok := parse('42') or { -1 }
	bad := parse('4x') or { -1 }
	empty := parse('') or { -1 }
	println('${ok} ${bad} ${empty}')
	assert ok == 42
	assert bad == -1
	assert empty == -1
}
```
```output
42 -1 -1
```

**10. Дженерик-стек.** Напишите `Stack[T]` с `push(item T)` и `pop() ?T`, затем используйте его для `int` и `string`. *(Глава 10)*

```v
struct Stack[T] {
mut:
	items []T
}

fn (mut s Stack[T]) push(item T) {
	s.items << item
}

fn (mut s Stack[T]) pop() ?T {
	if s.items.len == 0 {
		return none
	}
	last := s.items[s.items.len - 1]
	s.items = s.items[..s.items.len - 1]
	return last
}

fn main() {
	mut ints := Stack[int]{}
	ints.push(1)
	ints.push(2)
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	println(ints.pop() or { -1 })
	mut words := Stack[string]{}
	words.push('V')
	println(words.pop() or { '' })
}
```
```output
2
1
-1
V
```

`pop` возвращает `?T`, поэтому пустой стек - это `none`, а блок `or` в месте вызова решает, что это значит.

**11. Имена полей во время компиляции.** Напишите дженерик-функцию, возвращающую имена полей структуры, через `$for`. *(Глава 12)*

```v
struct User {
	name string
	age  int
	seen bool
}

fn field_names[T]() []string {
	mut names := []string{}
	$for field in T.fields {
		names << field.name
	}
	return names
}

fn main() {
	println(field_names[User]())
}
```
```output
['name', 'age', 'seen']
```

`$for` выполняется во время компиляции, по разу на поле, и исчезает из работающей программы.

## Конкурентность

**7. Параллельная сумма.** Просуммируйте две половины массива в отдельных потоках, затем объедините результаты через канал. *(Глава 14)*

```v
fn sum(part []int, ch chan int) {
	mut total := 0
	for v in part {
		total += v
	}
	ch <- total
}

fn main() {
	ch := chan int{}
	for part in [[1, 2, 3], [4, 5, 6]] {
		spawn sum(part, ch)
	}
	total := <-ch + <-ch
	println('total ${total}')
	assert total == 21
}
```
```output
total 21
```

## Целая программа

**8. Счётчик слов в командной строке.** Напишите инструмент, который принимает имя файла, считает в нём строки, слова и символы и печатает таблицу. Он должен обрабатывать отсутствующий файл без паники. *(Главы 12 и 20)*

```v
import os

struct Stats {
mut:
	lines int
	words int
	chars int
}

fn stats_of(text string) Stats {
	mut s := Stats{}
	for line in text.split_into_lines() {
		s.lines++
		s.words += line.split(' ').filter(it != '').len
		s.chars += line.len + 1
	}
	return s
}

fn main() {
	path := 'stats.txt'
	os.write_file(path, 'one two\nthree\n') or { panic(err) }
	text := os.read_file(path) or { panic(err) }
	s := stats_of(text)
	println('lines ${s.lines} words ${s.words} chars ${s.chars}')
	assert s.lines == 2
	assert s.words == 3
	assert s.chars == 14
}
```
```output
lines 2 words 3 chars 14
```

## Куда двигаться дальше

Упражнения выше намеренно небольшие; глава книги заканчивается ещё тремя, по размеру темы. Когда они даются легко, следующий шаг - собственный проект: инструмент, который вы хотите видеть существующим, сервер, отвечающий на вопрос, или порт небольшой программы с другого языка.
