# Функции и замыкания

Функция - это `fn name(args) return_type { ... }`. Подробности - в
[Функциях](ch03-03-functions.md) и [Функциональных возможностях](ch13-functional-features.md).

## Функция

```v
fn add(a int, b int) int {
	return a + b
}

fn main() {
	println(add(2, 3))
}
```
```output
5
```

## Изменение аргумента

Аргументы неизменяемы, если не помечены `mut`, и вызывающая сторона помечает вызов:

```v
fn double(mut nums []int) {
	for i in 0 .. nums.len {
		nums[i] *= 2
	}
}

fn main() {
	mut nums := [1, 2, 3]
	double(mut nums)
	println(nums)
}
```
```output
[2, 4, 6]
```

## Возврат нескольких значений

Верните структуру, когда одного значения недостаточно:

```v
struct Div {
	quotient  int
	remainder int
}

fn divide(a int, b int) Div {
	return Div{ quotient: a / b, remainder: a % b }
}

fn main() {
	d := divide(17, 5)
	println('${d.quotient} remainder ${d.remainder}')
}
```
```output
3 remainder 2
```

## Замыкания

Замыкание перечисляет то, что захватывает, и захват - это копия:

```v
fn make_counter() fn () int {
	mut count := 0
	return fn [mut count] () int {
		count++
		return count
	}
}

fn main() {
	counter := make_counter()
	println(counter())
	println(counter())
}
```
```output
1
2
```

## Функции как значения

```v
fn apply(f fn (int) int, n int) int {
	return f(n)
}

fn square(n int) int {
	return n * n
}

fn main() {
	println(apply(square, 5))
	println(apply(fn (n int) int { return n + 1 }, 5))
}
```
```output
25
6
```

## Далее

[Структуры, перечисления и match](by-example-05-structs-and-enums.md).
