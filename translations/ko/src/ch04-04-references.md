# 참조

참조 - `&T`로 씁니다 - 는 다른 값을 가리키는 값입니다. 일상적인 용도가 두
가지 있습니다: 큰 데이터의 복사를 피하기, 그리고 함수가 호출자의 값을 바꾸게
하기.

## 주소와 역참조

`&x`는 `x`의 주소이고, `*p`는 주소 `p`에 있는 값을 읽습니다:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p`는 `&int`이고 `q`는 `&Point`입니다. 타입이 반대편에 무엇이 있는지
말해 줍니다.

## 매개변수로서의 참조

포인터 매개변수는 큰 struct의 복사를 피합니다. 그 뒤의 값을 바꾸려면 매개변수와
인자 둘 다 `mut`으로 표시해야 합니다:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

흔한 형태는 호출 지점에서 `&`를 쓰지 않는 같은 아이디어입니다: `mut` struct
매개변수는 어차피 참조로 전달됩니다:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut`은 배열, 인터페이스, 맵, 포인터, struct와 그 별칭에만 허용됩니다. 숫자는
가변으로 넘길 수 없습니다 - 새 값을 반환하세요:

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

## 배열은 이미 참조 같다

배열 변수는 버퍼를 가리키는 헤더를 들고 있으므로, `mut` 배열 매개변수를 가진
함수는 호출자의 원소를 바꿉니다:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## 포인터 리시버를 가진 메서드

메서드는 리시버를 가진 함수입니다. 리시버의 `mut`도 같은 방식으로 동작합니다
([Struct](ch05-structs.md) 참조):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## 수명: 참조는 값보다 오래 살 수 없다

참조는 가리키는 값이 살아 있는 동안만 유효합니다. 지역 변수의 주소를
반환하는 것은 버그입니다 - 호출자가 읽을 때 프레임은 이미 사라졌습니다:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V에는 Rust 스타일의 수명 애노테이션이 없습니다. 할 수 있는 것은 컴파일
시점에 검사하고, 나머지는 여러분의 책임입니다.

## 더 깊이 들어가기

- 지역 변수의 주소는 스택 주소입니다. 안전한 코드에서 `&x`는 허용되지만,
  변수의 수명을 넘겨 저장하는 것은 안전하지 않습니다.
- 포인터 산술(`p + 1`)은 `unsafe` 안에서만 가능합니다 -
  [Chapter 12: 고급 기능](ch12-advanced-features.md) 참조.
- C 인터롭은 경계를 넘어 원시 포인터(`voidptr`)를 전달합니다; 포인터를 살려
  두는 규칙은 [C 인터롭](ch15-c-interop.md)에 있습니다.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `fn f(mut x int)` | 컴파일 에러: 가변 인자는 배열, 인터페이스, 맵, 포인터, struct 또는 그 별칭에만 허용 | 새 값을 반환 |
| `fn bump(mut c Counter)`에 `bump(c)` | 컴파일 에러: 인자가 가변이 아님 | `bump(mut c)` 호출 |
| 낡은 포인터로 읽기 | 정의되지 않은 동작 | 소유자를 살려 두기 |
| `&`가 복사할 거라 기대 | 가리킬 뿐, 복제하지 않음 | 복사본은 `.clone()` 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `&x` | `x`의 주소 |
| `p := &T{}` | 새 struct 값을 가리키는 포인터 |
| `*p` | `p`가 가리키는 값 |
| `p.field` | 포인터를 통한 필드 접근 (자동 역참조) |
| `fn f(x &T)` | 포인터를 통해 읽기 |
| `fn f(mut x &T)` + `f(mut &x)` | 포인터를 통해 바꾸기 |
| `fn f(mut x T)` + `f(mut x)` | struct 인자를 바꾸는 흔한 방법 |

## 연습 문제

1. `fn swap(mut a int, mut b int)`를 작성해 보세요 - 그리고 왜 컴파일되지 않는지 설명한 뒤, 대신 `swap(a int, b int) (int, int)`를 작성하세요.
2. `inc()`와 `reset()` 메서드를 가진 `Counter` struct를 만들어 둘 다 호출해 보세요.
3. `&Point`에 대해 `println(*q)`가 무엇을 출력할지 예측한 뒤 확인해 보세요.

## 다음

[Memory Internals](ch04-05-memory-internals.md)
