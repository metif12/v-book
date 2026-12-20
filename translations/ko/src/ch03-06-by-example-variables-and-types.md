# 변수와 타입

`:=`는 선언하고, `mut`은 변경을 허용하며, 타입은 추론됩니다. 설명은 [변수와 가변성](ch03-01-variables.md)과 [데이터 타입](ch03-02-data-types.md)에 있습니다.

## 선언과 변경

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

`mut`으로 선언하지 않은 변수에 대입하면 런타임 에러가 아니라 컴파일 에러입니다.

## 타입은 추론되지만, 물어볼 수도 있습니다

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

## 변환은 명시적입니다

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

## 상수

```v
const max_retries = 3

fn main() {
	println(max_retries)
}
```
```output
3
```

## 고정 폭 정수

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

## 다음

[제어 흐름](ch03-07-by-example-flow-of-control.md).
