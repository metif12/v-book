# Sum Type

sum type은 정해진 다른 타입들의 집합 중 정확히 하나를 담는 타입입니다.
인터페이스나 타입 없는 덩어리에 기대지 않고 "이 값은 원이거나 사각형"을
표현하는 V의 답입니다: 컴파일러가 가능한 모든 변형을 알고, `match`가 각각을
올바른 필드와 함께 다룰 수 있습니다.

## 기초

`type Name = A | B | C`로 sum type을 선언합니다:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

`Shape`가 필요한 곳에 `Circle`을 넘기면 암묵적으로 변환됩니다. `Circle`
분기 안에서 컴파일러는 `s`를 `Circle`로 좁히므로 `s.radius`가 합법입니다.
변환은 명시적일 수도 있습니다: `Shape(c)`.

## `is`와 `as`

`is`는 변형을 검사하고, `if` 안에서는 타입을 좁힙니다:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as`는 어떤 변형인지 이미 알 때 sum 값을 그 변형으로 변환합니다:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

틀린 변형에 `as` 캐스트를 하면 컴파일 에러가 아니라 런타임 패닉입니다.
패닉은 `as cast: cannot cast main.Rectangle to main.Circle`이라고 읽힙니다.
`match`나 `is` 검사를 선호하세요.

## 한 분기에 여러 변형

같이 다루는 경우라면 한 분기에 둘 이상의 타입을 나열할 수 있습니다:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

그 분기는 단일 변형으로 좁혀지지 않으므로, 안에서 변형별 필드를 읽을 수
없습니다.

## sum type 위의 메서드

메서드는 다른 타입처럼 sum type에 붙으며, 각각 `self`에 대해 match합니다:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## 원시 타입과 배열을 변형으로

변형이 struct일 필요는 없습니다 - 원시 타입, 배열, 참조를 포함해 어떤
타입이든 됩니다:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## 더 깊이 들어가기

### Match는 빠짐없어야 한다

모든 sum type 변형이 `match`에 나타나야 하고, 아니면 컴파일러가 거부합니다:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

모든 변형이 다뤄지면 `else`를 추가하는 것 자체가 에러입니다: 컴파일러는
match가 빠짐없다고 말하고 `else`가 불필요하다고 합니다. 어떤 변형이 정말로
처리되지 않는 동안에만 `else`를 쓰세요.

### 동등과 출력

sum 값은 payload들이 그럴 때 `==`와 `!=`로 비교되고, 변형을 감싼 sum
type으로 출력됩니다:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### 변형이 하나인 `type` 선언은 별개의 타입이다

`type One = Circle`은 별칭이 아닙니다: 유일한 변형이 `Circle`인 새 이름의
타입이고, `One(Circle{...})`로 출력됩니다.

### sum type은 참조를 담을 수 있다

변형이 참조일 수 있으며, 이는 재귀 구조가 자식을 복사하지 않게 합니다:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `match`에서 변형 누락 | `` match must be exhaustive `` | 분기를 추가하거나 `else` |
| 모든 변형이 다뤄졌는데 `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` 제거 |
| 좁히지 않고 `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | `Circle` 분기나 `if s is Circle` 사용 |
| `Rectangle`에 `s as Circle` | 런타임 패닉: `as cast: cannot cast ...` | 먼저 `is`로 검사하거나 `match` 사용 |
| `none`을 변형으로 추가 | `` named sum type cannot have none as its variant `` | 옵셔널 sum type에는 `?Shape` 사용 |
| 인터페이스의 동적 디스패치를 기대 | sum type은 구체 타입의 닫힌 집합 | 열린 다형성에는 인터페이스 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `type S = A ...` | sum type 선언; 변형은 `|`로 구분 |
| `S(a)` | 변형을 sum type으로 변환 |
| `match s { A { ... } B { ... } }` | 각 변형을 좁혀서 다루기 |
| `s is A` | 변형 검사; `if` 안에서 좁힘 |
| `s as A` | 변형으로 변환; 틀리면 패닉 |

## 연습 문제

1. `type Expr = int | string`을 정의한 뒤, `match`로 `describe(e Expr) string`을 작성해 보세요.
2. `Shape`에 `Square` 변형을 추가하고, 모든 변형을 다루는 `perimeter()` 메서드를 작성해 보세요.
3. 일부러 틀린 변형에 `as`를 호출해 패닉을 읽어 본 뒤, `is`로 다시 작성해 보세요.

## 다음

[패턴 매칭](ch06-03-pattern-matching.md)
