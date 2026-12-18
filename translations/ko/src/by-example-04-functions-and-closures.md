# 함수와 클로저

함수는 `fn name(args) return_type { ... }`입니다. 자세한 내용은 [함수](ch03-03-functions.md)와 [함수형 기능](ch13-functional-features.md)에 있습니다.

## 함수

```v
fn add(a int, b int) int {
	return a + b
}

fn main() {
	println(add(2, 3))
}
```
```output
5
```

## 인자 변경하기

인자는 `mut`으로 표시하지 않는 한 불변이고, 호출하는 쪽이 호출을 표시합니다:

```v
fn double(mut nums []int) {
	for i in 0 .. nums.len {
		nums[i] *= 2
	}
}

fn main() {
	mut nums := [1, 2, 3]
	double(mut nums)
	println(nums)
}
```
```output
[2, 4, 6]
```

## 여러 값 반환하기

값 하나로 충분하지 않으면 struct를 반환하세요:

```v
struct Div {
	quotient  int
	remainder int
}

fn divide(a int, b int) Div {
	return Div{ quotient: a / b, remainder: a % b }
}

fn main() {
	d := divide(17, 5)
	println('${d.quotient} remainder ${d.remainder}')
}
```
```output
3 remainder 2
```

## 클로저

클로저는 캡처하는 것을 나열하고, 캡처는 복사본입니다:

```v
fn make_counter() fn () int {
	mut count := 0
	return fn [mut count] () int {
		count++
		return count
	}
}

fn main() {
	counter := make_counter()
	println(counter())
	println(counter())
}
```
```output
1
2
```

## 값으로서의 함수

```v
fn apply(f fn (int) int, n int) int {
	return f(n)
}

fn square(n int) int {
	return n * n
}

fn main() {
	println(apply(square, 5))
	println(apply(fn (n int) int { return n + 1 }, 5))
}
```
```output
25
6
```

## 다음

[Struct, Enum과 Match](by-example-05-structs-and-enums.md).
