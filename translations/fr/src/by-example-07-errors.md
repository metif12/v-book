# Erreurs : Option et Result

V n'a pas d'exceptions. Une valeur est soit là (`?T`), soit l'appel a échoué (`!T`), et le compilateur vous oblige à la traiter. Voir [Gestion des erreurs](ch09-error-handling.md).

## Option : une valeur qui peut manquer

```v
fn find(items []int, needle int) ?int {
	for i, item in items {
		if item == needle {
			return i
		}
	}
	return none
}

fn main() {
	println(find([10, 20, 30], 20) or { -1 })
	println(find([10, 20, 30], 99) or { -1 })
}
```
```output
1
-1
```

## Result : une valeur ou une erreur

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('cannot halve an odd number')
	}
	return n / 2
}

fn main() {
	println(half(10) or { 0 })
	println(half(7) or { 0 })
}
```
```output
5
0
```

## Propager avec ?

`?` dans une fonction qui retourne `!T` fait remonter l'échec dans la chaîne d'appels :

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('odd')
	}
	return n / 2
}

fn halve_twice(n int) !int {
	a := half(n)!
	return half(a)!
}

fn main() {
	println(halve_twice(8) or { -1 })
	println(halve_twice(7) or { -1 })
}
```
```output
2
-1
```

## Inspecter l'erreur

```v
fn risky(n int) !int {
	if n < 0 {
		return error('negative: ${n}')
	}
	return n
}

fn main() {
	if value := risky(-1) {
		println(value)
	} else {
		println('failed: ${err.msg()}')
	}
}
```
```output
failed: negative: -1
```

## Suivant

[Génériques et code à la compilation](by-example-08-generics-and-comptime.md).
