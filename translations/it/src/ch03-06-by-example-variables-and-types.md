# Variabili e Tipi

`:=` dichiara, `mut` permette una modifica, e il tipo viene inferito. La prosa è in
[Variabili e Mutabilità](ch03-01-variables.md) e [Tipi di Dato](ch03-02-data-types.md).

## Dichiarare e mutare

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

Assegnare a una variabile che non è stata dichiarata `mut` è un errore di
compilazione, non di runtime.

## I tipi sono inferiti, e possono essere richiesti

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

## Le conversioni sono esplicite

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

## Costanti

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Interi a larghezza fissa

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

## Avanti

[Flusso di Controllo](ch03-07-by-example-flow-of-control.md).
