# Calling C

```v
#flag linux -lm
#include <math.h>

fn C.sqrt(f64) f64

fn main() {
	println(C.sqrt(16.0))
}
```
```output
4.0
```

Работу делают три строки:

- `#include <math.h>` вставляется в сгенерированный C, поэтому C-компилятор видит
  настоящее объявление.
- `fn C.sqrt(f64) f64` повторно объявляет только вызываемую функцию, с типами V. V
  не разбирает заголовок, поэтому ничего не знает о `sqrt`, пока вы не напишете
  эту строку. Тело не нужно - реализация живёт в библиотеке C.
- `#flag linux -lm` передаёт `-lm` линкеру C только в Linux, где `sqrt`
  живёт в математической библиотеке. В Windows эта строка игнорируется, и программа
  всё равно собирается.

Имена параметров в объявлении `C.` необязательны; важны только типы.

## Строковые литералы C

Функции C, принимающие текст, обычно принимают `char*`. В V строковый литерал C
пишется `c'...'` - это C-строка с нулевым терминатором, а не строка V:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	C.puts(c'Hello, World!')
}
```
```output
Hello, World!
```

`byteptr` - указатель на сырые байты - тип, который `puts` принимает для своего аргумента
C-строки. `c'...'` **не** интерполирует, в отличие от обычных строк
V:

```v
#include <stdio.h>

fn C.puts(byteptr) int

fn main() {
	name := 'V'
	println(name)
	C.puts(c'hello ${name}')
}
```
```output
V
hello ${name}
```

Он печатает буквальный текст `hello ${name}`. Сначала постройте строку на стороне V,
затем передайте её C-представление.

## Передача строк V в C

Строка V завершается нулём, а её поле `str` - это лежащий в основе `char*`.
Объявите параметр как `charptr` (или `&char`) и передайте `s.str`:

```v
#include <string.h>

fn C.strlen(charptr) uint

fn main() {
	s := 'hello'
	println(s.len)
	println(C.strlen(charptr(s.str)))
	println(C.strlen(c'world'))
}
```
```output
5
5
5
```

`uint` соответствует `size_t` из C для возвращаемого значения. Строка V должна оставаться живой,
пока C использует указатель - что здесь гарантировано, потому что вызов возвращается
до того, как `s` выйдет из области видимости.

В обратную сторону `cstring_to_vstring` копирует C-строку в строку
V. Это небезопасно, потому что V не может проверить, что указатель действителен и
завершён нулём:

```v
#include <stdlib.h>

fn C.getenv(&char) &char

fn main() {
	p := C.getenv(c'PATH')
	if p == unsafe { nil } {
		println('PATH is not set')
		return
	}
	s := unsafe { cstring_to_vstring(p) }
	println(s.len > 0)
}
```
```output
true
```

## Вариадические функции C

`printf` и его семейство принимают формат и переменное число аргументов. V
объявляет их как `...voidptr`, а параметр формата - как `const_format &char`,
чтобы `const` не потерялся:

```v
#include <stdio.h>

fn C.printf(const_format &char, ...voidptr) int

fn main() {
	name := 'V'
	C.printf(c'hello %s\n', name.str)
	C.printf(c'number %d\n', 42)
}
```
```output
hello V
number 42
```

Для строки V передавайте `name.str`, для чисел - само значение. C-компилятор
не может проверить формат по аргументам - неверный спецификатор `%` это
неопределённое поведение, а не ошибка V.
