# Chapter 6: Enum과 Sum Type

"정해진 집합 중 하나"를 위한 두 가지 타입. enum은 이름 붙은 상수들의 정해진
집합 중 하나입니다 - 색, 상태, 방향. sum type은 정해진 *타입* 집합 중
하나입니다 - 원이나 사각형 중 하나인 도형, int나 string 중 하나인 값. 둘 다
검사되는 타입이고, 둘 다 V의 패턴 매칭 구성인 `match`와 자연스럽게 짝을
이룹니다.

## Enum

enum은 변형(variant)들의 집합을 선언합니다. 각 변형은 정수 값을 가지며,
컴파일러는 enum 타입의 값이 그중 하나인지 검사합니다:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

`match` 분기 안에서 `.red`는 `Color.red`의 축약형입니다. enum은 명시적
값을 가질 수도 있고(`ok = 200`), 더 좁은 정수 기반을 쓸 수도 있으며
(`enum Code as u8`), `@[flag]`로 비트 플래그가 되고, `int`와 상호 변환할
수 있습니다. 모두 [Enum](ch06-01-enums.md)에 있습니다.

## Sum Type

sum type은 기존 타입들의 합집합에 이름을 붙입니다:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

`Circle` 분기 안에서 컴파일러는 `s`가 `Circle`임을 알므로 `s.radius`가
합법입니다. 그 좁히기가 핵심입니다: match가 모든 변형을 다루고, 각 분기가
올바른 타입을 봅니다. `is` 검사와 `as` 캐스트를 포함한 전체 이야기는
[Sum Type](ch06-02-sum-types.md)에 있습니다.

## 패턴 매칭

`match`는 값을 분기들과 비교하고 처음 맞는 것을 실행합니다. 표현식이기도
하므로 값을 만들어 낼 수 있습니다:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x`는 옵셔널에 값이 있을 때만 풀어 줍니다 - [패턴 매칭](ch06-03-pattern-matching.md)에서
다루는 여러 패턴 형태 중 하나입니다.

## 더 깊이 들어가기: 빠짐없음 검사는 균일하지 않다

sum type에 대한 match는 모든 변형을 다뤄야 하고, 아니면 컴파일러가
거부합니다. enum에 대한 match는 같은 방식으로 검사되지 *않습니다*: 변형
하나를 빠뜨려도 컴파일되고, 매칭되지 않은 값은 정의되지 않은 결과로
떨어집니다. 항상 모든 enum 변형을 나열하거나 `else`를 추가하세요. 이
비대칭은 놓치기 쉽고 기억할 가치가 있습니다;
[패턴 매칭](ch06-03-pattern-matching.md)에서 시연합니다.

## 이 장에서

| 페이지 | 다루는 것 |
|---|---|
| [Enum](ch06-01-enums.md) | 변형, 값, `from`, 플래그, 기반 타입 |
| [Sum Type](ch06-02-sum-types.md) | 타입의 합집합, `is`, `as`, 메서드, 빠짐없음 |
| [패턴 매칭](ch06-03-pattern-matching.md) | `match` 형태, 범위, 옵션, `match true`를 통한 가드 |
| [Struct, Enum과 Match](ch06-04-by-example-structs-and-enums.md) | |

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `else` 없이 변형을 빠뜨린 enum `match` | 컴파일됨; 매칭되지 않은 값이 정의되지 않은 결과를 냄 | 모든 변형을 다루거나 `else` 추가 |
| `else` 없이 변형을 빠뜨린 sum type `match` | `` match must be exhaustive `` | 분기를 추가하거나 `else` |
| `Circle` 분기 밖에서 `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | 먼저 `match`나 `is`로 좁히기 |
| int에서 `Color(2)` 캐스트 | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` 사용 |
| 옵션을 값과 `match` | `` only checks against none `` | 먼저 풀기: `if v := x { ... }` |

## 연습 문제

1. 신호등을 `next()` 메서드를 가진 enum으로 모델링하고 match해 보세요.
2. `type Expr = int | string`을 정의하고 `describe(e Expr) string`을 작성해 보세요.
3. 변형 하나를 빠뜨린 enum match를 작성한 뒤 `else`를 추가하고 차이를 설명해 보세요.

## 다음

[Chapter 7: 모듈과 패키지](ch07-modules-and-packages.md)
