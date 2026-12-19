# Guards and Invariants

`$if`는 컴파일 중에 실행되고, `$compile_error`는 위반된 조건을 빌드 실패로 바꿉니다 - 제네릭 코드에 대한 간단한 형태의 계약입니다:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## assert로 만드는 불변식

`assert`는 작성된 지점에서 반드시 성립해야 하는 불변식을 진술합니다. 런타임에 검사되고(`-prod` 빌드에서는 제거됨), 경계에서 버그를 문서화하고 잡아내지만 - 불변식을 증명하지는 않습니다.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## 소유권 검사

`v -ownership`은 이동된 뒤의 값 사용을 거부하는 선택적 정적 분석입니다 - 컴파일 시점에 잡히는 use-after-free:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

모드에 대해서는 [가비지 컬렉션](ch04-02-garbage-collection.md)을 참조하세요.
