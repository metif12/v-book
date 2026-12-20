# Değişkenler ve Tipler

`:=` bildirir, `mut` değişikliğe izin verir ve tip çıkarılır. Düzyazı [Değişkenler ve Değişkenlik](ch03-01-variables.md) ile [Veri Tipleri](ch03-02-data-types.md) içinde.

## Bildirme ve değiştirme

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

`mut` olarak bildirilmemiş bir değişkene atama yapmak, çalışma zamanı hatası değil, derleme hatasıdır.

## Tipler çıkarılır ve sorulabilir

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

## Dönüşümler açıktır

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

## Sabitler

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## Sabit genişlikli tamsayılar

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

## Sonraki

[Kontrol Akışı](ch03-07-by-example-flow-of-control.md).
