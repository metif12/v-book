# 변수와 가변성

변수는 값에 붙인 이름입니다. V는 기본적으로 한 종류의 변수를 줍니다:
불변 변수입니다. 나중에 이름이 새 값을 가리켜야 한다면 `mut`으로 그렇게
말합니다. 그 단 하나의 규칙 - 표시하지 않는 한 불변 - 이 언어가 요구하는
습관이고, 컴파일러가 그것을 강제합니다.

## 기초

`:=`는 변수를 선언하고 첫 값을 줍니다. 타입은 그 값에서 추론됩니다:

```v
fn main() {
    name := 'V'
    println(name)
}
```
```output
V
```

`name`은 `string`입니다. `'V'`가 문자열 리터럴이기 때문입니다.

## 기본은 불변

바꾸려고 하면 컴파일 에러입니다:

```v ignore
fn main() {
    name := 'V'
    name = 'Go' // error: `name` is immutable, declare it with `mut` to make it mutable
}
```

메시지는 변수 이름과 해결책을 알려 줍니다. `mut`을 붙이면 대입이
허용됩니다:

```v
fn main() {
    mut name := 'V'
    name = 'Go'
    println(name)
}
```
```output
Go
```

`mut`은 타입이 아닙니다 - `name`은 여전히 `string`입니다. 컴파일 시점에
검사되는 권한이고, 런타임 비용은 없습니다.

## 카운터와 복합 대입

```v
fn main() {
    mut count := 0
    count = count + 1
    count++        // the same as count += 1
    count += 10
    println(count)
}
```
```output
12
```

## 선언과 대입은 다르다

`:=`는 이름을 선언하고, `=`는 이미 있는 이름에 새 값을 대입합니다.
같은 이름을 두 번 선언하는 것은 에러이고, V는 안쪽 블록이 바깥 이름을
가리는 것도 허용하지 않습니다:

```v ignore
fn main() {
    x := 1
    x := 2 // error: redefinition of `x`
}
```

```v ignore
fn main() {
    x := 1
    if x > 0 {
        x := 2 // error: redefinition of `x`
    }
}
```

다른 이름을 쓰거나 `=`로 대입하세요:

```v
fn main() {
    x := 1
    if x > 0 {
        y := 2
        println(y)
    }
    println(x)
}
```
```output
2
1
```

## 한 번에 여러 변수

`:=`와 `=`는 여러 이름에 함께 동작하므로, 스왑이 한 줄이 됩니다. 바뀔
이름마다 각자의 `mut`이 필요합니다:

```v
fn main() {
    mut a, mut b := 1, 2
    println('${a} ${b}')
    a, b = b, a
    println('${a} ${b}')
}
```
```output
1 2
2 1
```

## 값 버리기

`_`는 빈 식별자입니다: 필요 없는 값을 받아들입니다. 대개 여러 반환 값 중
하나일 때 씁니다.

```v
fn min_max(a int, b int) (int, int) {
    if a < b {
        return a, b
    }
    return b, a
}

fn main() {
    _, high := min_max(3, 7)
    println(high)
}
```
```output
7
```

## 추론과 명시적 변환

리터럴에는 기본 타입이 있습니다: `42`는 `int`, `3.14`는 `f64`, `'hi'`는
`string`, `true`는 `bool`입니다. V는 이들 사이를 암묵적으로 변환하지
않습니다 - 다른 타입이 필요하면 명시적으로 변환하세요:

```v
fn main() {
    a := 42        // int
    b := f64(a)    // explicit conversion
    c := int(3.9)  // 3: conversion truncates
    println('${a} ${b} ${c}')
}
```
```output
42 42.0 3
```

`int`는 기계어 한 단어입니다: 64비트 빌드에서는 8바이트, 32비트에서는
4바이트. 모든 원시 타입은 [데이터 타입](ch03-02-data-types.md)을
참조하세요.

## 상수

`const`는 컴파일 시점에 고정된 값의 이름입니다. 상수는 함수 밖에서
선언하며 결코 가변이 아닙니다:

```v
const max_players = 8
const greeting = 'hello'

fn main() {
    println('${greeting}, up to ${max_players} players')
}
```
```output
hello, up to 8 players
```

## 더 깊이 들어가기: 변수가 담는 것

대입은 두 부류의 타입에 대해 다르게 동작합니다:

- **값 타입** - `int`, `f64`, `bool`, `rune`, struct, 고정 크기 배열:
  `b := a`는 값을 복사합니다. `b`를 바꿔도 `a`는 바뀌지 않습니다.
- **참조 같은 타입** - `string`, 배열, 맵, 채널: 변수는 공유 데이터를
  가리키는 작은 헤더입니다. `b := a`는 데이터가 아니라 헤더를 복사하므로,
  두 이름이 같은 버퍼를 봅니다. 독립적인 복사본이 필요하면 `.clone()`을
  쓰세요.

```v
fn main() {
    mut a := [1, 2, 3]
    mut b := a          // the same buffer
    b[0] = 99
    println(a)          // [99, 2, 3]
    mut c := a.clone()  // an independent copy
    c[1] = 7
    println(a)          // [99, 2, 3]
    println(c)          // [99, 7, 3]
}
```
```output
[99, 2, 3]
[99, 2, 3]
[99, 7, 3]
```

배열을 함수에 넘기거나 struct에 저장할 때 이 점이 중요합니다. V가 언제
복사하고 언제 공유하는지까지 포함한 전체 그림은
[Chapter 4: 소유권과 메모리](ch04-ownership-and-memory.md)에 있습니다.

쓰이지 않는 변수는 경고일 뿐이지만, 그 경고는 고칠 가치가 있습니다 -
보통 오타를 뜻하기 때문입니다:

```v
fn main() {
    unused := 1
}
```

다른 언어에서 온 사람을 놀라게 하는 것 하나 더: 정수 오버플로는 패닉
대신 조용히 감싸 돕니다. `i64`의 최댓값에 1을 더하면 `i64`의 최솟값이
됩니다.

## 흔한 실수

| 실수 | 컴파일러가 하는 말 | 해결 |
|---|---|---|
| `mut` 없는 변수에 대입 | `` `x` is immutable, declare it with `mut` to make it mutable `` | `mut x := ...`로 작성 |
| 같은 이름 두 번 선언 | `` redefinition of `x` `` | `=`로 대입하거나 새 이름 선택 |
| `int`와 `f64` 섞기 | 타입 불일치 에러 | 명시적으로 변환: `f64(n)` |
| `:=`가 재대입할 거라 기대 | `` redefinition of `x` `` | `=` 사용 |

## 연습 문제

1. `mut score := 10`을 선언하고, 5를 더하고, 두 배로 만든 뒤 출력하세요.
2. 세 번째 변수 없이 한 문장으로 두 숫자를 스왑하세요.
3. `println(int(2.9))`가 무엇을 출력할지 예측한 뒤 확인하세요.

## 다음

[데이터 타입](ch03-02-data-types.md)
