# Variáveis e Tipos

`:=` declara, `mut` permite uma mudança, e o tipo é inferido. A prosa está em
[Variáveis e Mutabilidade](ch03-01-variables.md) e [Tipos de Dados](ch03-02-data-types.md).

## Declarando e mutando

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

Atribuir a uma variável que não foi declarada `mut` é um erro de compilação,
não de runtime.

## Os tipos são inferidos, e podem ser consultados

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

## Conversões são explícitas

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

## Inteiros de largura fixa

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

## Próximo

[Fluxo de Controle](ch03-07-by-example-flow-of-control.md).
