# Chapter 5: Struct

struct는 이름 붙은 필드들의 묶음입니다: 기존 타입들로 만든 새 타입 하나.
V가 점, 사용자, 설정, 트리 노드를 모델링하는 방식이고, 프로그램 데이터의
대부분이 취하는 모양입니다. V에는 클래스가 없습니다 - struct가 데이터를
들고, 메서드는 타입에 붙은 함수입니다 - 그래서 이 장이 객체 이야기 전체를
다룹니다: struct 정의하기, 메서드 주기, 임베딩으로 조합하기, 다른 모듈이
무엇을 볼 수 있는지 제어하기.

## 기초

struct 선언은 필드를 `name type`으로 나열하고, struct 리터럴은 이름으로
채웁니다:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

필드는 점으로 읽습니다. 위치 기반 형태 `Point{10, 20}`도 있는데, 선언
순서를 따릅니다 - 짧은 타입에는 유용하지만 순서가 바뀌면 위험합니다.

struct 필드는 기본적으로 불변이고, struct를 담은 변수도 마찬가지입니다.
필드를 바꾸려면 두 곳 모두 `mut`이 필요합니다:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:`은 섹션 헤더입니다: 그 아래의 모든 필드는 `mut` 인스턴스에서
가변입니다. `pub:`, `pub mut:` 그리고 `pub mut d int` 같은 인라인 형태는
가시성을 제어하며 [접근 제어자](ch05-04-access-modifiers.md)에서 다룹니다.

## 메서드

메서드는 첫 매개변수가 리시버인 함수입니다:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

값 리시버는 복사본 위에서 동작하고, `mut` 리시버는 원본을 바꿀 수 있습니다.
`str()`은 특별합니다: `println`과 문자열 보간이 그것을 호출하므로, `p`가
기본 필드 덤프 대신 `(3, 4)`로 출력됩니다. 포인터 리시버를 포함한 자세한
내용은 [메서드](ch05-02-methods.md)에 있습니다.

## 임베디드 struct

임베딩은 필드 이름 없이 struct를 다른 struct 안에 넣습니다. 안쪽 타입의
필드와 메서드가 바깥쪽으로 승격됩니다:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

이것은 상속이 아니라 합성입니다: 가상 디스패치가 없고, `Circle`은 `Point`가
아닙니다. [임베디드 Struct](ch05-03-embedded-structs.md)를 참조하세요.

## 접근 제어자

필드는 기본적으로 모듈에 비공개입니다. `pub`은 다른 모듈에서 필드를 읽을 수
있게 하고, `pub mut`은 읽을 수 있게 하되 여전히 부모 모듈 안에서만 쓸 수
있게 합니다:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

전체 표, 그리고 메서드와 선언의 가시성은
[접근 제어자](ch05-04-access-modifiers.md)에 있습니다.

## 더 깊이 들어가기: struct 복사는 얕다

struct를 대입하면 필드가 복사됩니다. 스칼라 필드는 그대로 복사되지만,
배열, 맵, 문자열 필드는 공유 데이터를 가리키는 헤더이므로 복사본이 그
데이터를 공유합니다:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
}
```
```output
1
[99, 2]
```

`h.inner.n`은 `1`로 남고(안쪽 struct가 복사됨), `h.items`는 바뀝니다(배열
버퍼가 공유됨). 일반 변수에서와 같은 값 대 참조의 구분이며,
[변수와 가변성](ch03-01-variables.md)에서 설명합니다.

struct 선언은 리터럴이 만들어지는 방식이나 타입이 배치되는 방식을 바꾸는
속성도 받습니다. 가장 흔한 것은 `@[required]`(모든 리터럴에서 필드를
설정해야 함), `@[params]`(마지막 struct 인자를 생략할 수 있음),
`@[noinit]`(모듈 밖에서 타입을 생성할 수 없음),
`@[packed]`(필드 사이 패딩 없음, C 인터롭용)입니다. 각각은
[Struct 정의하기](ch05-01-defining-structs.md)에서 시연합니다.

## 이 장에서

| 페이지 | 다루는 것 |
|---|---|
| [Struct 정의하기](ch05-01-defining-structs.md) | 선언, 리터럴, 기본값, 갱신 문법, 속성 |
| [메서드](ch05-02-methods.md) | 리시버, `str()`, 포인터 리시버, 체이닝 |
| [임베디드 Struct](ch05-03-embedded-structs.md) | 필드와 메서드 승격, 이름 충돌 |
| [접근 제어자](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, 모듈 경계 |
| [Struct Internals](ch05-06-struct-internals.md) | |

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `x int`로 선언된 필드에 `p.x = 5` | `` field `x` of struct `Point` is immutable `` | 필드를 `mut:` 아래에, 변수를 `mut`으로 선언 |
| `mut`이 아닌 변수를 통해 필드 변경 | 변수가 불변임 | `mut p := ...`로 작성 |
| struct 복사가 배열을 깊게 복사한다고 가정 | 두 복사본이 배열 버퍼를 공유 | 필드 복제: `h2.items = h.items.clone()` |
| 임베딩을 상속으로 취급 | `Point`가 필요한 곳에 `Circle`이 받아들여지지 않음 | `c.Point`를 넘기거나 인터페이스 사용 |
| 필드 순서를 바꾼 뒤 위치 기반 리터럴 | 값이 엉뚱한 필드에 들어가거나 타입 에러 | 이름 있는 필드 사용: `Point{x: 1, y: 2}` |

## 연습 문제

1. `title`, `author`, `tags []string` 필드를 가진 `Book`을 모델링하고 `str()` 메서드로 출력해 보세요.
2. `Counter` struct에 `mut` 리시버를 가진 `increment()` 메서드를 주고 세 번 호출해 보세요.
3. `Timestamp` struct를 `Note`에 임베드한 뒤, `Note`를 통해 승격된 메서드를 호출해 보세요.

## 다음

[Chapter 6: Enum과 Sum Type](ch06-enums-and-sum-types.md)
