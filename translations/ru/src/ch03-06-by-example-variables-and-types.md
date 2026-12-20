# Переменные и типы

`:=` объявляет, `mut` разрешает изменение, а тип выводится. Объяснение словами - в
[Переменных и изменяемости](ch03-01-variables.md) и [Типах данных](ch03-02-data-types.md).

## Объявление и изменение

```v
fn main() {
	language := 'V'
	mut year := 2019
	year = 2026
	println('${language} ${year}')
}
```
```output
V 2026
```

Присваивание переменной, объявленной без `mut`, - ошибка компиляции, а не времени
выполнения.

## Типы выводятся, и их можно запросить

```v
fn main() {
	n := 42
	pi := 3.14
	ok := true
	letter := `V`
	println(typeof(n))
	println(typeof(pi))
	println(typeof(ok))
	println(typeof(letter))
}
```
```output
int
f64
bool
rune
```

## Преобразования явные

```v
fn main() {
	n := 42
	wide := i64(n)
	small := u8(n)
	as_float := f64(n)
	println(wide)
	println(small)
	println(as_float)
}
```
```output
42
42
42.0
```

## Константы

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Целые числа фиксированной ширины

```v
fn main() {
	a := i8(127)
	b := u16(65535)
	c := i64(9_000_000_000)
	println('${a} ${b} ${c}')
}
```
```output
127 65535 9000000000
```

## Далее

[Управляющие конструкции](ch03-07-by-example-flow-of-control.md).
