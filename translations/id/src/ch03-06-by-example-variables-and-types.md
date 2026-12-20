# Variabel dan Tipe

`:=` mendeklarasikan, `mut` mengizinkan perubahan, dan tipenya diinferensi. Prosanya ada di [Variabel dan Mutabilitas](ch03-01-variables.md) dan [Tipe Data](ch03-02-data-types.md).

## Mendeklarasikan dan memutasi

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

Memberi nilai ke variabel yang tidak dideklarasikan `mut` adalah error kompilasi, bukan error runtime.

## Tipe diinferensi, dan bisa ditanyakan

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

## Konversi bersifat eksplisit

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

## Konstanta

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Integer dengan lebar tetap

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

## Berikutnya

[Alur Kontrol](ch03-07-by-example-flow-of-control.md).
