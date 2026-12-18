# Funções e Closures

Uma função é `fn name(args) return_type { ... }`. Os detalhes estão em
[Funções](ch03-03-functions.md) e [Recursos Funcionais](ch13-functional-features.md).

## Uma função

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

## Mutando um argumento

Argumentos são imutáveis a menos que marcados com `mut`, e quem chama marca a
chamada:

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

## Retornando vários valores

Retorne uma struct quando um valor não basta:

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

## Closures

Uma closure lista o que captura, e a captura é uma cópia:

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

## Funções como valores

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

## Próximo

[Structs, Enums e Match](by-example-05-structs-and-enums.md).
