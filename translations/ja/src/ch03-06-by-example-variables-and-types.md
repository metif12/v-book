# 変数と型

`:=`は宣言し、`mut`は変更を許し、型は推論されます。文章の説明は[変数と可変性](ch03-01-variables.md)と[データ型](ch03-02-data-types.md)にあります。

## 宣言と変更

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

`mut`を付けずに宣言した変数への代入は、実行時のエラーではなくコンパイルエラーです。

## 型は推論され、尋ねることもできる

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

## 変換は明示的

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

## 定数

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## 固定幅の整数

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

## 次へ

[制御フロー](ch03-07-by-example-flow-of-control.md)。
