# Variablen und Typen

`:=` deklariert, `mut` erlaubt eine Änderung, und der Typ wird abgeleitet. Die
Erklärung steht in [Variablen und Veränderbarkeit](ch03-01-variables.md) und
[Datentypen](ch03-02-data-types.md).

## Deklarieren und verändern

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

Die Zuweisung an eine Variable, die nicht als `mut` deklariert wurde, ist ein
Compilerfehler, kein Laufzeitfehler.

## Typen werden abgeleitet, und man kann sie erfragen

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

## Konvertierungen sind explizit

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

## Konstanten

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Ganzzahlen fester Breite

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

## Weiter

[Kontrollfluss](ch03-07-by-example-flow-of-control.md).
