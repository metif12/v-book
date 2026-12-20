# Fonctions et closures

Une fonction s'écrit `fn nom(args) type_de_retour { ... }`. Les détails sont dans [Fonctions](ch03-03-functions.md) et [Fonctionnalités fonctionnelles](ch11-functional-features.md).

## Une fonction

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

## Modifier un argument

Les arguments sont immuables sauf s'ils sont marqués `mut`, et l'appelant marque l'appel :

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

## Retourner plusieurs valeurs

Retournez une struct quand une valeur ne suffit pas :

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

Une closure liste ce qu'elle capture, et la capture est une copie :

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

## Les fonctions comme valeurs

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

## Suivant

[Chapitre 12 : Fonctionnalités avancées](ch12-advanced-features.md).
