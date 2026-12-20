# 패턴 매칭

`match`는 V의 다방향 분기입니다. 값을 패턴 목록과 비교하고 처음 맞는 분기를
실행하며 - 많은 언어의 `switch`와 달리 - 표현식이므로 구성 전체가 값을 만들어
낼 수 있습니다. 숫자, 문자열, 룬, enum, 옵션, sum type에 동작하므로
[Chapter 6](ch06-enums-and-sum-types.md)의 자연스러운 짝입니다.

## 기초

각 분기는 패턴과 블록입니다. `else`는 어떤 패턴에도 맞지 않은 것을 받습니다:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

쉼표는 한 분기에 여러 값을 나열하고, `a...b`는 양끝을 포함하는 범위입니다:
`3...5`는 `3`, `4`, `5`에 맞습니다. `else` 분기는 패턴이 덮지 않는 값을
받습니다 - 그것이 없으면 매칭되지 않은 `int`가 조용히 영값을 만들어 냅니다.

같은 형태가 문자열에도 동작하고, 매칭된 분기의 마지막 표현식이 `match` 전체의
값이 됩니다:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## 조건에 매칭하기

`true`에 매칭하면 `match`가 `if - else if - else` 체인이 됩니다:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

가드가 있는 분기를 쓰는 관용적인 방법입니다 - 분기마다 조건 하나, 우선순위
순서대로.

## Enum

enum에서 `.variant`는 `Enum.variant`의 축약형이고, 분기는 상태 기계처럼
읽힙니다:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Sum type

sum type에 매칭하면 변형 타입들을 이름 짓습니다. 분기 안에서 값은 그 타입으로
좁혀집니다:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

여기에는 `else`가 없고, 컴파일러가 모든 변형이 다뤄졌음을 강제합니다: 빠진
분기는 에러이고, 불필요한 `else`도 에러입니다.

## 옵션

옵셔널 값은 `none`에 매칭하고, 나머지는 `else`로 갑니다:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

`else` 분기 안에서 `o`는 여전히 `?int`입니다 - 값을 쓰려면
`if v := o { ... }`나 `or`로 풀어야 합니다.

## 더 깊이 들어가기

### 범위는 양끝을 포함하고 점 세 개를 쓴다

`1...5`는 `1`부터 `5`까지 맞습니다. 배타적 형태 `1..5`는 거부됩니다:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

범위는 `int`와 `rune`(그리고 그 타입들의 상수)에 동작합니다:

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Enum match는 검사되지 않고, sum type match는 검사된다

enum에 대한 `match`는 변형이 빠져도 컴파일됩니다. 그 변형이 런타임에
나타나면 표현식은 정의되지 않은 결과를 냅니다 - 어떤 실행에서는 빈 문자열,
다른 실행에서는 크래시. 항상 모든 변형을 나열하거나 `else`를 추가하세요.

sum type에 대한 `match`는 컴파일 시점에 검사되므로, enum에서 온 안전
습관이 거기서는 불필요합니다 - 그리고 모든 것이 다뤄지면 `else`는
금지됩니다.

### 배열은 내용으로 매칭된다

패턴이 배열일 수 있고, 원소 단위로 비교합니다:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### 패턴이 될 수 없는 것

- Struct 리터럴: `Point{x: 1, y: 2}`는 match 분기에서 문법 에러입니다.
  대신 필드를 매칭하거나 `if`를 쓰세요.
- 옵션 안의 값: `match o { 5 { ... } }`는
  `` match expression with Option type only checks against `none` ``와 함께
  거부됩니다. 먼저 푸세요.
- 결과에 대한 `ok` / `err` 분기: V에는 그런 패턴이 없습니다. `!T`는
  `or { ... }`나 `!`로 처리하세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 분기에서 `1..5` | `` match only supports inclusive (`...`) ranges `` | `1...5`로 작성 |
| `else` 없이 enum 변형 누락 | 컴파일됨; 런타임에 정의되지 않은 결과 | 모든 변형을 다루거나 `else` 추가 |
| sum type 변형 누락 | `` match must be exhaustive `` | 분기 추가 |
| 빠짐없는 sum type match에 `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` 제거 |
| 옵션을 값과 매칭 | `` only checks against `none` `` | `if v := o`로 풀기 |
| match에서 `ok` / `err` | `` undefined ident: `ok` `` | `or { ... }` 또는 `!` 사용 |
| 패턴으로 `Point{x: 1}` | `` invalid expression: unexpected token `{` `` | `p.x`를 매칭하거나 `if` 사용 |

## 레퍼런스

| 패턴 | 매칭 대상 |
|---|---|
| `5` | 정확한 값 |
| `1, 2` | 여러 값 중 아무거나 |
| `1...5` | 양끝을 포함하는 범위 |
| `'text'` | 문자열 |
| `.variant` | enum 변형 |
| `Type { ... }` | sum type 변형, 좁혀짐 |
| `none` | 빈 옵션 |
| `else` | 위에서 매칭되지 않은 모든 것 |
| `match true { cond { ... } }` | 불리언 조건 |

## 연습 문제

1. 범위를 사용해 `fn season(month int) string`을 작성하고, 잘못된 월에는 `else`를 쓰세요.
2. `?string`을 매칭해 보세요: 빈 경우에는 `none`을 출력하고, 그렇지 않으면 값을 푸세요.
3. `Shape`에 `Square` 변형을 추가하고, `area`와 `else`가 없는 새 `match` 둘 다에서 다뤄 보세요.

## 다음

[Struct, Enum과 Match](ch06-04-by-example-structs-and-enums.md)
