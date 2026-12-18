# 에러: Option과 Result

V에는 예외가 없습니다. 값은 있거나(`?T`) 호출이 실패했거나(`!T`) 둘 중 하나이고, 컴파일러가 그것을 처리하도록 만듭니다. [에러 처리](ch09-error-handling.md)를 참고하세요.

## Option: 없을 수 있는 값

```v
fn find(items []int, needle int) ?int {
	for i, item in items {
		if item == needle {
			return i
		}
	}
	return none
}

fn main() {
	println(find([10, 20, 30], 20) or { -1 })
	println(find([10, 20, 30], 99) or { -1 })
}
```
```output
1
-1
```

## Result: 값 또는 에러

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('cannot halve an odd number')
	}
	return n / 2
}

fn main() {
	println(half(10) or { 0 })
	println(half(7) or { 0 })
}
```
```output
5
0
```

## ?로 전파하기

`!T`를 반환하는 함수 안에서 `?`는 실패를 호출 체인 위로 전달합니다:

```v
fn half(n int) !int {
	if n % 2 != 0 {
		return error('odd')
	}
	return n / 2
}

fn halve_twice(n int) !int {
	a := half(n)!
	return half(a)!
}

fn main() {
	println(halve_twice(8) or { -1 })
	println(halve_twice(7) or { -1 })
}
```
```output
2
-1
```

## 에러 들여다보기

```v
fn risky(n int) !int {
	if n < 0 {
		return error('negative: ${n}')
	}
	return n
}

fn main() {
	if value := risky(-1) {
		println(value)
	} else {
		println('failed: ${err.msg()}')
	}
}
```
```output
failed: negative: -1
```

## 다음

[제네릭과 컴프타임](by-example-08-generics-and-comptime.md).
