# 메서드

메서드는 리시버를 가진 함수입니다: 리시버는 메서드가 호출되는 값입니다.
리시버는 이름 앞 괄호 안에 씁니다:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()`은 특별합니다: 타입이 그것을 정의하면 `println`과 문자열 보간이
호출합니다. 그래서 struct가 원시 필드 대신 `(10, 20)`으로 출력되는
것입니다.

## 값 리시버는 복사본 위에서 동작한다

`mut` 없는 리시버는 값의 복사본입니다. 메서드는 그것을 읽을 수 있고,
바꾼다면 복사본만 바뀝니다:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc`는 `mut` 리시버를 가집니다: 원본을 바꾸며, 호출 지점에서 변수가 `mut`으로
선언되어 있어야 합니다. `peek`은 아무것도 바꿀 수 없습니다.

## 포인터 리시버

리시버로 `&T`를 쓰면 값 대신 주소를 넘깁니다 - 읽기만 하고 싶은 큰 struct에
유용합니다:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## 별칭 위의 메서드

타입 별칭도 메서드를 가질 수 있습니다. 원시 타입에 동작을 더하는
방법입니다:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

`f64(c)` 캐스트가 필요합니다: 별칭은 별개의 타입이고, V는 명시적으로
변환합니다.

## 체이닝

값을 반환하는 메서드는 체이닝할 수 있습니다:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## 더 깊이 들어가기

- 메서드는 타입의 이름 공간에 삽니다: `Point.str`과 `Vec.str`은 충돌하지
  않지만, 같은 타입에서 같은 이름을 다른 매개변수 타입으로 오버로드할 수는
  없습니다.
- `mut` 리시버는 참조로 전달됩니다 - `mut` 함수 인자와 같은 규칙입니다
  ([함수](ch03-03-functions.md)).
- 인터페이스 메서드 집합은 메서드로 이루어지므로, 타입은 올바른 메서드를
  가지면 인터페이스를 "구현"합니다
  ([고급 기능](ch12-advanced-features.md) 참조).

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `mut`이 아닌 값에 `mut` 메서드 호출 | 컴파일 에러 | 변수를 `mut`으로 선언 |
| 값 리시버가 원본을 바꾼다고 기대 | 복사본을 바꿈 | `mut` 리시버 사용 |
| 리시버 없는 `fn str() string` | 메서드가 아니라 일반 함수 | `(p Point)` 추가 |
| 리시버 타입 빠뜨리기 | 컴파일 에러 | 리시버를 명시적으로 작성 |

## 연습 문제

1. `Rectangle` struct에 `area()`와 `scale(factor int)` 메서드를 주세요.
2. `Money` struct에 `str()`을 정의해 `12.50 USD`로 출력되게 하세요.
3. `Celsius` 별칭과 `fahrenheit()`, `kelvin()` 메서드를 모두 추가해 보세요.

## 다음

[임베디드 Struct](ch05-03-embedded-structs.md)
