# 함수

함수는 이름 붙은 작업 조각입니다: 이름과, 필요한 값(매개변수), 그리고 돌려주는
것(반환 타입)을 줍니다. V에는 일반 함수와 타입 위의 메서드가 있습니다 - 이
페이지는 일반 함수를 다루고, 메서드는 [Struct](ch05-structs.md)에 있습니다.

## 선언과 호출

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

시그니처를 왼쪽에서 오른쪽으로 읽으면: `fn`, 이름, `name type` 쌍으로 된
매개변수들, 그다음 반환 타입입니다. `main`은 특별합니다: 매개변수도 없고
아무것도 반환하지 않습니다.

## 매개변수는 불변

모든 변수처럼, 매개변수도 따로 선언하지 않는 한 읽기 전용입니다:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut`은 배열, 인터페이스, 맵, 포인터, struct에만 허용됩니다.
숫자라면 대신 새 값을 반환하세요:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

인자가 struct나 배열일 때 `mut`은 함수가 호출자의 값을 바꾸게 해 줍니다 -
그 내용은 [소유권과 메모리](ch04-ownership-and-memory.md)에서 다룹니다.

## 값 반환하기

함수는 아무것도, 하나, 또는 여러 값을 반환할 수 있습니다:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)`는 반환 타입들의 튜플입니다. 호출하는 쪽에서 전부 풀어 받거나,
`_`로 하나를 버릴 수 있습니다:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return`은 함수를 일찍 끝내기도 합니다. 중첩보다 종종 더 명확합니다:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## 가변 인자 함수

`...T`로 쓰인 매개변수는 `T` 타입 인자를 몇 개든 받고, 배열로 묶입니다:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## 함수는 끌어올려진다

함수는 자신을 선언하는 줄보다 먼저 호출할 수 있습니다:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## 값으로서의 함수

함수의 타입은 `fn (int) int`처럼 씁니다 - 괄호 안의 매개변수들, 그다음
반환 타입. 덕분에 함수를 다른 값처럼 넘길 수 있습니다:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

`fn (...) { ... }`로 쓰는 익명 함수는
[함수형 기능](ch13-functional-features.md)에서 더 깊이 다룹니다.

## 재귀

함수는 자신을 호출할 수 있습니다; 기저 사례가 그것을 멈춥니다:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## 실패할 수 있는 함수

반환 타입이 `?T`이면 "값 또는 없음", `!T`이면 "값 또는 에러"입니다.
호출자는 값을 쓰기 전에 실패를 처리해야 합니다:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

이것이 [에러 처리](ch09-error-handling.md)의 주제입니다.

## 더 깊이 들어가기

- 함수에는 기본 매개변수 값이 없고, V에는 오버로딩이 없습니다: 각 이름은
  한 번만 선언됩니다.
- 함수 안에서 선언된 모든 것은 그 함수에 지역적입니다: 반환 값(또는 `mut`
  인자)을 통하지 않고는 아무것도 밖으로 새지 않습니다.
- `@[inline]`은 작은 함수를 인라인하라고 컴파일러에 요청합니다 - 핫 경로를
  위한 힌트이며, [성능](ch22-performance-and-benchmarking.md)에서 다룹니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `int` 매개변수에 `mut` | 컴파일 에러: 가변 인자는 배열, 인터페이스, 맵, 포인터, struct 또는 그 별칭에만 허용 | 새 값을 반환 |
| 매개변수 변경 | 컴파일 에러: 불변임 | `mut` 선언(struct/배열) 또는 값 반환 |
| 반환 타입 빠뜨리기 | 함수가 값을 반환할 수 없음 | 매개변수 뒤에 `int`, `string`, ... 추가 |
| 같은 이름의 함수 두 개 | 컴파일 에러 | 하나 이름 바꾸기 |

## 연습 문제

1. 내장 함수 없이 `max(a int, b int) int`를 작성해 보세요.
2. `count_vowels(s string) int`를 작성하고 `'naïve'`에 대해 출력해 보세요.
3. 재귀 `fib(n int) int`를 작성하고 반복 버전과 `fib(10)`을 비교해 보세요.

## 다음

[주석](ch03-04-comments.md)
