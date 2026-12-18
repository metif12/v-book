# Привет, мир!

Каждая программа на V с чего-то начинается. Эта страница - весь ритуал целиком, на
примере; прозу см. в [Привет, мир!](ch01-02-hello-world.md).

## Самая маленькая программа

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` - точка входа, а `println` записывает одну строку в стандартный вывод.

## Значения в строке

Интерполяция строк использует `${...}` внутри одинарных кавычек:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## Комментарии

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## Операторы выполняются по порядку

Фигурные скобки группируют операторы, точек с запятой нет, и `main` выполняет их
сверху вниз:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## Далее

Продолжите с [Переменных и типов](by-example-02-variables-and-types.md) или
прочитайте [Главу 1: Начало работы](ch01-getting-started.md), где всё рассказано
подробно.
