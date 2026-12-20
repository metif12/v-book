# Variables y Tipos

`:=` declara, `mut` permite un cambio, y el tipo se infiere. La prosa está en [Variables y Mutabilidad](ch03-01-variables.md) y [Tipos de Datos](ch03-02-data-types.md).

## Declarar y mutar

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

Asignar a una variable que no se declaró `mut` es un error de compilación, no de ejecución.

## Los tipos se infieren, y se pueden pedir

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

## Las conversiones son explícitas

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

## Enteros de ancho fijo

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

## Siguiente

[Flujo de Control](ch03-07-by-example-flow-of-control.md).
