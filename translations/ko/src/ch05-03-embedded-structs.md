# 임베디드 Struct

임베딩은 필드 이름 없이 struct를 다른 struct 안에 넣습니다. 안쪽 struct의
필드와 메서드가 바깥쪽으로 승격되며, V가 상속 없이 "has a" 관계를 표현하는
방식입니다: `Circle`은 `Point`와 반지름을 가지고, 점의 필드를 직접 쓸 수
있습니다.

## 값 임베딩하기

바깥 struct 안의 한 줄에 타입 이름만 씁니다:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

임베드된 필드는 타입 이름을 유지하므로, 명시적 형태인 `p.Name.first`는 항상
사용할 수 있습니다. `p.first`라고 쓸 수 있는 것은 승격 덕분입니다.

## 승격된 필드 초기화하기

리터럴은 안쪽 struct를 직접 만들지 않고 승격된 이름을 바로 설정할 수
있습니다:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

두 스타일 모두 유효합니다; 여러 임베드된 struct가 필드 이름을 공유할 때는
명시적인 `Name: Name{...}` 형태가 더 명확합니다.

## 메서드를 위한 임베딩

임베딩하는 흔한 이유는 메서드 승격입니다. 작고 재사용 가능한 타입이 자신의
동작을 함께 가져옵니다:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note`는 아무것도 선언하지 않고도 자신의 `text`와 `Timestamp`의
`age_seconds`를 가집니다.

## 이름 충돌 해결하기

두 임베드된 타입이 같은 이름을 노출하면 참조가 모호해지고 컴파일러가
거부합니다:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

해결책은 사용하는 지점에서 명시하는 것입니다:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

바깥 struct 자체에 선언된 필드는 같은 이름의 단일 임베드 필드를 이깁니다:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## 더 깊이 들어가기

### 바깥 메서드가 승격된 메서드를 덮어쓴다

바깥 타입이 임베드된 타입의 메서드와 같은 이름의 메서드를 선언하면, 직접
호출에서는 바깥 것이 이깁니다. 임베드된 메서드는 필드 이름을 통해 여전히
도달 가능합니다:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()`는 승격된 메서드, `c.describe()`는 `Child`의 것,
`c.Base.describe()`는 임베드된 것입니다.

### 모듈을 넘어서는 내보낸 멤버가 승격된다

다른 모듈의 `pub` struct를 임베드하면 그 `pub` 필드와 `pub` 메서드가
승격되어, 바깥 타입이 자기 것처럼 쓸 수 있습니다:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### 임베딩은 상속이 아니다

임베드된 struct는 struct 안의 값이지, 기반 클래스가 아닙니다. 가상
디스패치가 없습니다: 임베드된 값에 대한 메서드 호출은 그 값 자신의 메서드를
실행합니다. 그리고 `Note`는 `Timestamp`가 필요한 곳에 넘길 수 없습니다 -
대신 `note.Timestamp`를 넘기세요:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

다형성 - 하나의 함수가 여러 타입을 받는 것 - 이 필요하면 인터페이스나 sum
type을 쓰세요. [Chapter 6](ch06-enums-and-sum-types.md)을 참조하세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 두 개의 임베드된 `value` 필드에서 `o.value` | `` ambiguous field `value` `` | 한정하기: `o.Alpha.value` |
| 승격된 필드가 하위 타입이라 기대 | `Note`는 `Timestamp`가 아님 | `note.Timestamp`를 넘기기 |
| 임베드된 struct 초기화 잊기 | 영값을 받음 | `Name: Name{...}` 또는 승격된 필드 설정 |
| 바깥 메서드가 가상으로 덮어써진다 가정 | 바깥 메서드가 이름으로 그냥 이김 | 안쪽 것은 `c.Base.describe()` 호출 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `struct Outer { Inner }` | `Inner`를 값으로 임베드 |
| `Outer{Inner: Inner{...}}` | 임베드된 값을 명시적으로 초기화 |
| `Outer{field: ...}` | 승격된 필드를 직접 초기화 |
| `o.field` | 승격된 필드 접근 |
| `o.Inner.field` | 명시적 필드 접근 |
| `o.method()` | 승격되거나 덮어써진 메서드 호출 |
| `o.Inner.method()` | 임베드된 타입의 메서드를 명시적으로 호출 |

## 연습 문제

1. `Rect`를 `Frame`에 임베드하고 `Frame`에서 승격된 메서드를 보여 보세요.
2. 둘 다 `Timestamp`를 임베드하는 두 struct를 작성하고, 각각에 `age_seconds`를 호출해 보세요.
3. 일부러 이름 충돌을 만들고, 호출 지점에서 명시하는 것으로 해결해 보세요.

## 다음

[접근 제어자](ch05-04-access-modifiers.md)
