# Errori: Option e Result

V non ha eccezioni. Un valore o c'è (`?T`) o la chiamata è fallita (`!T`),
e il compilatore ti obbliga a gestirlo. Vedi [Gestione degli Errori](ch09-error-handling.md).

## Option: un valore che potrebbe mancare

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

## Result: un valore o un errore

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

## Propagare con ?

`?` dentro una funzione che restituisce `!T` passa il fallimento su per la catena di chiamate:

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

## Ispezionare l'errore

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

## Avanti

[Generics e Comptime](by-example-08-generics-and-comptime.md).
