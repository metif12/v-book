# Enum

enum은 정해진 이름 있는 값들의 집합을 가진 타입입니다. 상수 집합을 컴파일러가
검사할 수 있는 타입으로 바꾸므로, `Color`를 받는 함수에 요일을 넘길 수
없습니다. 각 변형은 내부적으로 정수 값을 가지며, 그래서 enum은 저렴하고
해시 가능하며 변환이 쉽습니다.

## enum 선언하기

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

`match` 분기 안에서 `.up`은 `Direction.up`을 뜻합니다 - 매칭되는 값에서
타입을 이미 알기 때문입니다. 이 축약형은 대상 타입을 아는 대입에서도
동작합니다(`steps = .left`).

## 값과 변환

기본적으로 첫 변형은 `0`이고 그다음은 하나씩 커지므로, enum은 `int`로
변환됩니다:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

명시적 값 뒤의 번호는 그 값에서 이어집니다:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b`는 `0`(`-1` 다음)이고 `d`는 `11`(`10` 다음)입니다.

`E.from(n)`은 반대 방향으로 가며, 모든 정수가 변형인 것은 아니므로 결과를
반환합니다:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from`은 범위를 벗어난 숫자에 대해 `invalid value`로 실패합니다.

## `str()`과 커스텀 이름

`str()`은 변형의 식별자를 문자열로 반환하고, `println`이 그것을 사용합니다:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

자신만의 `str()` 메서드를 정의하면 그 기본값을 대체합니다:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## 기반 정수 타입

기본 기반 타입은 `int`입니다. `as`는 더 좁은 타입을 고르며, 값의 크기를
줄입니다:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## 플래그 enum

`@[flag]`는 변형을 비트 플래그로 만듭니다 - 값 `1`, `2`, `4`, ... - 따라서
`|`로 조합하고 `&`나 `.has()`로 검사합니다:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

플래그는 정수 하나로 이동하는 옵션 집합에 이상적입니다.

## 맵 키로서의 enum

enum은 해시 가능하므로 맵 키로 잘 동작합니다 - 상태 표, 또는 옵션별
레이블:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## 더 깊이 들어가기

### 값은 유일해야 한다

같은 값을 가진 두 변형은 컴파일 에러입니다:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

중복이 의도적일 때 - 예를 들어 같은 상태의 별칭 - 컴파일러는
`@[_allow_multiple_values]`를 제안하지만, 아껴 쓰세요. `str()`과 `from()`은
중복 중 하나만 이름 지을 수 있기 때문입니다.

### 동등만이 정의된다

`==`와 `!=`는 enum에서 동작하고, 순서 비교는 그렇지 않습니다:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

비교하거나 산술해야 할 때는 `int()`로 변환하세요.

### 정수를 enum으로 캐스팅하는 것은 unsafe하다

`E.from(n)`은 검사되지만, 원시 캐스트는 그렇지 않고, V는 그렇다고 말하기를
요구합니다:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### enum match는 빠짐없음을 검사하지 않는다

sum type에 대한 match와 달리, enum에 대한 match는 모든 변형을 다룰 필요가
없습니다. 값이 어느 분기에도 걸리지 않으면 결과는 정의되지 않습니다 - 대개
영값, 때로는 더 나쁜 것. 항상 모든 변형을 다루거나 `else`를 추가하세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 같은 값을 가진 두 변형 | `` enum value `1` already exists `` | 각각 고유한 값을 주거나 `@[_allow_multiple_values]`로 허용 |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)`로 비교 |
| `unsafe` 없이 `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` 사용 |
| enum에 대한 빠짐없지 않은 `match` | 컴파일됨; 매칭되지 않은 값이 정의되지 않은 결과를 냄 | 모든 변형을 나열하거나 `else` 추가 |
| `str()`이 커스텀 레이블을 반환한다 기대 | 재정의하지 않으면 식별자를 반환 | `fn (e E) str() string` 정의 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `enum E { a b c }` | 값이 `0`, `1`, `2`인 변형 |
| `enum E { a = 10 b }` | 명시적 값과 이어진 값 |
| `enum E as u8` | 더 좁은 기반 정수 타입 |
| `@[flag] enum E` | 비트 플래그: `1`, `2`, `4`, ... |
| `E.a` / `.a` | 한정된 / 축약형 변형 |
| `int(e)` | 기반 정수 |
| `e.str()` | 변형 이름, 또는 재정의 |
| `E.from(n)` | 정수에서 `!E` |
| `unsafe { E(n) }` | 정수에서 검사 없는 캐스트 |

## 연습 문제

1. 신호등을 red, green, yellow를 순환하는 `next()` 메서드를 가진 enum으로 모델링해 보세요.
2. 요일을 위한 enum과 `is_weekend() bool` 메서드를 작성해 보세요.
3. 권한 `read`, `write`, `exec`의 `@[flag]` enum을 주고, 둘을 조합한 뒤 `has()`로 각각 검사해 보세요.

## 다음

[Sum Type](ch06-02-sum-types.md)
