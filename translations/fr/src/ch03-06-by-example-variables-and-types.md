# Variables et types

`:=` déclare, `mut` autorise une modification, et le type est inféré. La prose est dans [Variables et mutabilité](ch03-01-variables.md) et [Types de données](ch03-02-data-types.md).

## Déclarer et modifier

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

Assigner à une variable qui n'a pas été déclarée `mut` est une erreur de compilation, pas une erreur d'exécution.

## Les types sont inférés, et on peut les demander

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

## Les conversions sont explicites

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

## Constantes

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Entiers à largeur fixe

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

## Suivant

[Flux de contrôle](ch03-07-by-example-flow-of-control.md).
