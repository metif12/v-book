# Types and Exhaustiveness

enum과 `match`를 함께 쓰면 빠진 경우가 컴파일 에러가 됩니다:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

네 번째 변형을 추가하면 모든 `match`가 그것을 처리할 때까지 이 함수는 컴파일을 멈춥니다. 그것이 구성에 의한 증명입니다: 컴파일러가 불완전한 프로그램을 거부합니다.

## null 대신 옵션

타입 시스템이 빠진 경우를 반드시 처리하게 합니다:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

`none`이 무엇을 뜻하는지 결정하지 않고 그 값을 쓰는 방법은 없습니다.
