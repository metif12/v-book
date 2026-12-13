# Option 타입

옵션은 없을 수도 있는 값입니다: `?T`는 `T`이거나 `none`입니다. V에는 `null`이 없으므로, "여기에는 아무것도 없다"는 컴파일러가 여러분에게 처리하게 만드는 타입입니다. 빗나간 맵 조회나 아무것도 찾지 못한 검색은 옵션을 반환합니다.

## 기초

`?T`를 반환하는 함수는 값을 반환하거나 `none`을 반환합니다:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

`or` 블록은 결과가 `none`일 때만 실행되고, 마지막 표현식이 폴백입니다. 옵션을 그대로 출력하면 래퍼가 보입니다: `Option(5)`.

## 옵션 만들기

어떤 표현식이든 캐스트로 옵션으로 바꿀 수 있고, 여러 표준 연산이 이미 옵션을 반환합니다 - 예를 들어 맵 조회:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

struct 필드도 옵셔널일 수 있고, 설정에서 "설정되지 않음"을 표현하는 방식입니다:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## 풀기

네 가지 형태가 대부분의 코드를 덮습니다. 첫째는 기본값입니다:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

둘째는 함수를 떠나는 것입니다 - `main`에서는 `or { return }`, 다른 옵션 함수에서는 `or { return none }`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

셋째는 `if` 가드로, 성공 분기에서만 풉니다:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

넷째는 `?`로 `none`을 호출자에게 전파하는 것입니다:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?`는 자신도 옵션을 반환하는 함수 안에서만 허용됩니다.

## 더 깊이 들어가기

**`or`는 값 타입을 만들어 내거나, 떠나야 합니다.** `x or { none }`은 컴파일 에러입니다: 블록은 `none`이 아니라 `int`를 제공해야 합니다. 전파하고 싶을 때는 `or { return none }`을 쓰세요.

**옵션은 불리언이 아닙니다.** `x`가 `?int`일 때 `if x`는 "non-bool type `?int` used as if condition"으로 실패합니다. `if x != none`, `if` 가드, 또는 `or`를 쓰세요.

**`if x != none`은 분기 안에서만 풉니다.** 밖에서는 `x`가 다시 옵션입니다:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

첫 줄은 `6`을 출력하고, 둘째 줄은 `Option(5)`를 출력합니다. 검사가 변수를 바꾸지 않았기 때문입니다.

**`match`도 풀어 주지 않습니다.** `none` 분기는 동작하지만, `else` 분기는 여전히 옵션을 받습니다:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

`some Option(5)`를 출력합니다. 풀린 값을 원할 때는 `or`나 `if` 가드를 선호하세요.

**옵션은 값으로 비교됩니다.** `==`와 `!=`는 같은 타입의 두 옵션 사이에서, 그리고 `none`과 비교할 때 동작합니다:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?`와 `!`는 서로 바꿔 쓸 수 없습니다.** `?`는 옵션만 전파합니다; 결과 호출에 쓰면 폐기 예정입니다 ("propagating a Result like an Option is deprecated, use `r(n)!`"). 옵션 호출에 `!`를 쓰면 컴파일 에러입니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `f`가 `?T`를 반환하는데 `x := f()` | 컴파일 에러: 호출에 `or` 블록이나 `?`가 필요 | `or { ... }` 추가 또는 전파 |
| `x`가 `?int`인데 `if x` | 컴파일 에러: 불리언이 아닌 타입 | `if x != none` 또는 `if` 가드 |
| `or { none }` | 컴파일 에러: 블록이 `T`를 제공해야 함 | `or { return none }` |
| 옵션 함수에 `f()!` | 컴파일 에러: `!`는 Result를 전파 | `f()?` 또는 `or` |
| 결과 함수에 `r()?` | 폐기 예정 에러 | `r()!` |
| `if x != none` 후 `x`를 `int`로 사용 | 여전히 옵션임 | 사용을 분기 안에 유지 |
| `match`의 `else`가 풀어 준다 가정 | 여전히 옵션을 들고 있음 | `or` 또는 가드 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `?T` | `T` 또는 `none` |
| `none` | 없는 값 |
| `?int(x)` | 명시적 옵션 값 |
| `x or { fallback }` | 풀거나, 폴백 사용 |
| `x or { return none }` | 풀거나, 전파 |
| `x or { panic('message') }` | 풀거나, 중단 |
| `x?` | `none` 전파 (호출자는 `?T` 반환) |
| `if x := f() { } else { }` | 성공 분기에서 풀기 |
| `if x != none { }` | 검사, 분기 안에서는 풀림 |
| `m[key]` | 맵 조회, 이미 옵션 |
| `x == y`, `x == none` | 옵션 동등 비교 |

## 연습 문제

1. 첫 짝수를 반환하거나 `none`을 반환하는 `first_even(items []int) ?int`을 작성해 보세요. 기본값으로 한 번, `?` 전파로 한 번 호출해 보세요.
2. struct에 옵셔널 필드를 주세요. `or`로 읽고, `none`을 대입하고, 다시 읽은 뒤 두 출력을 설명해 보세요.
3. `!int` 함수 안에서 `?int` 함수를 호출해 보세요. 에러를 읽고, 에러를 반환하는 `or` 블록으로 고쳐 보세요.

## 다음

[Result 타입](ch09-02-result-type.md)
