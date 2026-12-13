# 주석

코드는 작성자에게 한 번 설명합니다. 주석은 나중에, 맥락 없이 읽는 사람에게
다시 설명합니다. V의 주석 문법은 최소한이고, 아래 관례는 표준 라이브러리가
따르는 것입니다.

## 한 줄 주석

`//`는 줄 끝까지 이어지는 주석을 시작합니다:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V에는 블록 주석이 없습니다. 네 줄짜리 주석이 될 것 같다면, 코드 이름을 바꿔야
한다는 신호이거나 설명이 README에 속한다는 신호입니다.

## 문서 주석

선언 바로 위에 놓인 `//` 주석은 그 선언의 문서입니다. `v doc`과 `v missdoc`이
그것을 읽고, 에디터가 마우스를 올리면 보여 주는 것도 그것입니다:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

문서 주석은 3인칭 현재 시제로, 문서화하는 대상의 이름으로 시작합니다:
"Return"이 아니라 "returns". 호출자가 무엇을 얻는지를 설명하지, 함수가
내부에서 어떻게 동작하는지를 설명하지 않습니다.

모듈에는 문서 주석이 하나 있으며, 파일 맨 위 `module` 줄 뒤에 놓입니다:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

모듈 주석은 `module` 줄과 첫 선언 사이에 놓이고, 특정 함수가 아니라 모듈
전체를 설명합니다.

> **참고**
> `module main` 파일에서는 `fn main` 위의 문서 주석이 프로그램 자신의
> 설명이므로, 한 문장으로 유지하세요.

## 끝나지 않은 작업 표시하기

`TODO`나 `FIXME` 주석은 다음 독자를 위한 메모이고, 에디터가 밑줄을 긋습니다:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

설명하는 줄 옆에 두고, 이유를 적으세요 — "TODO: support negative widths
(#42)"는 작업이고, "TODO"는 장식입니다.

## 제값을 하는 주석

쓸모 있는 주석은 왜를 말합니다. 코드가 이미 무엇을 말하고 있기 때문입니다:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

다음 독자는 지연이 두 배씩 늘어난다는 것을 볼 수 있습니다. 의도적이라는
것은 볼 수 없습니다.

## 연습 문제

1. 코드를 다시 말하는 주석(`i++ // increment i`)을 골라 지우세요. 코드를 다시
   말하는 주석이 남지 않을 때까지 반복하세요.
2. 앞에서 작성한 함수에 `v doc`이 기대하는 스타일로 문서 주석을 작성해 보세요.
3. 자신의 모듈에 `v doc`을 실행하고, 모든 내보낸 선언에 주석이 있는지 확인해
   보세요.
