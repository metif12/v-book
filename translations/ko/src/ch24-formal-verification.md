# Chapter 24: 형식 검증과 V

## 형식 검증이란

테스팅은 시도해 본 경우들에서 성질이 성립함을 보여 줍니다. 형식 검증은 프로그램을 수학적 대상으로 다루며 **모든** 실행에서 성립함을 보여 줍니다. 보통의 재료는 명세(사전 조건, 사후 조건, 불변식), 프로그램 의미론의 모델, 그리고 명세가 따라온다는 것을 증명하는 도구 - 타입 검사기, 모델 검사기, SMT 솔버, 증명 보조기 - 입니다.

## V의 현재 위치

V에는 **형식 검증기가 없습니다**: `requires`/`ensures` 계약도, 루프 불변식도, SMT 통합도, 증명 보조기도 없습니다. 있는 것은 컴파일 시점에 통째로 부류를 없애는 검사들의 집합입니다 - 증명을 쓰지 않고 얻는 가벼운 검증:

| 보장 | 메커니즘 |
|---|---|
| 모든 값에 타입이 있음 | 정적 타이핑, 암묵 변환 없음 |
| null 역참조 없음 | `?T` 옵션 |
| 실패가 처리됨 | `!T` 결과 |
| 닫힌 집합이 처리됨 | Sum type과 빠짐없는 `match` |
| 이동 후 사용 없음 (선택) | `-ownership` |
| 타입별 코드가 유효함 | `$compile_error`와 `$if` |
| 경계에서의 불변식 | `assert`와 테스트 |

## 빠짐없음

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

## 컴파일 시점 가드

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

## 검증을 염두에 둔 설계

- **불법 상태를 표현 불가능하게 만드세요.** 서로 모순될 수 있는 플래그가 가득한 struct보다 sum type을 선호하세요.
- **경계에서 검증하고, 그다음 타입을 믿으세요.** 입력을 한 번 파싱해 틀릴 수 없는 타입으로 만드세요.
- **믿는 것을 어서션하세요.** 절대 발화하지 않는 `assert`는 문서이고, 발화하는 것은 일찍 발견한 버그입니다.
- **예제가 아니라 성질을 테스트하세요.** "모든 목록에 대해, 두 번 정렬하는 것은 한 번 정렬하는 것과 같다"는 표본 하나보다 많이 잡습니다.
- **가진 검사기를 켜세요** (`-ownership`, 동시성 테스트에는 `-race`).

## V가 오늘 증명할 수 없는 것

- 함수 계약과 루프 불변식.
- 정수 오버플로의 부재 - 산술은 조용히 감싸 돕니다.
- 데이터 레이스로부터의 자유 - `-race`는 런타임에 레이스를 탐지할 뿐, 부재를 증명하지 않습니다.
- 종료.

## 레퍼런스

| 원하는 것 | V가 주는 것 |
|---|---|
| enum의 모든 값에 대한 성질 | 빠짐없는 `match` |
| null 크래시 없음 | `?T` |
| 처리된 에러 | `!T` |
| 컴파일 시점 사전 조건 | `$if` + `$compile_error` |
| 런타임 불변식 | `assert` |
| 정적으로 검사된 이동 | `-ownership` |
| 테스트 중 발견된 레이스 | `-race` |

## 연습 문제

1. 세 가지 도형의 enum에 대한 `match`를 작성하고 네 번째 변형을 추가해 보세요 - 컴파일러 에러를 읽어 보세요.
2. `$else` 분기에서 `$compile_error`를 호출하는 제네릭 함수를 작성하고 `bool`로 구체화해 보세요.
3. 최댓값을 계산하는 함수에 `assert`를 추가하고, 어떤 입력이 그것을 깨뜨릴지 설명해 보세요.

## 다음

[부록 A: 키워드](appendix-a-keywords.md)
