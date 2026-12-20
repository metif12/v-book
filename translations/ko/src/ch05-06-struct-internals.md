# Struct Internals

## 출력과 비교

`println`은 struct를 필드 단위로 출력하고, 같은 타입의 두 struct는 `==`로
비교합니다:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

`str()` 메서드가 있는 struct는 그것을 통해 출력됩니다 -
[메서드](ch05-02-methods.md)를 참조하세요.

## 더 깊이 들어가기

### struct 대입은 필드를 복사하고, 그 뒤의 데이터는 복사하지 않는다

struct는 값 타입입니다: `b := a`는 모든 필드를 복사합니다. 스칼라 필드에는
완전한 복사지만, 배열, 맵, 문자열 필드는 공유 데이터를 가리키는 헤더라서
복사본이 같은 버퍼를 별칭으로 갖습니다:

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
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n`은 `1`로 남지만, `h.items`도 바뀝니다. 복사본이 독립적이어야 할
때는 배열 필드를 복제하세요: `h2.items = h.items.clone()`.

### 레이아웃과 속성

struct 필드는 정렬을 위해 패딩됩니다. 보통은 그것이 원하는 바이고, struct가
C로 넘어갈 때는 피해야 하는 것이 되기도 합니다:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]`는 패딩을 없앱니다(여기서는 `8` 대신 `5`바이트). 바이너리 형식과
C 인터롭 - 레이아웃이 계약의 일부인 곳 - 에 쓰세요.

1바이트 필드는 `u8`로 씁니다: 현재 V에서 `byte`는 타입이 아니므로,
`b byte`는 알 수 없는 타입 에러로 실패합니다.

필드 이름은 `type` 같은 키워드일 수 있습니다 - 필드 위치에서는
허용됩니다:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

struct의 `@[noinit]`은 모듈 밖에서의 모든 리터럴을 막으므로, 값을 얻는 유일한
방법은 팩토리 함수입니다. 라이브러리가 생성 중 불변식을 강제하는
방식입니다:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `x int`로 선언된 필드에 `p.x = 5` | `` field `x` of struct `Point` is immutable `` | 필드를 `mut:` 아래에, 변수를 `mut`으로 선언 |
| `@[required]` 필드 누락 | `` field `Request.id` must be initialized `` | 리터럴에서 설정 |
| 필드 순서를 바꾼 뒤 위치 기반 리터럴 | 값이 엉뚱한 필드에 들어가거나 타입 에러 | 이름 있는 필드 사용 |
| struct 복사가 배열을 깊게 복사한다고 기대 | 두 복사본이 배열 버퍼를 공유 | 필드를 명시적으로 복제 |
| `@[params]` 함수를 필드 없이 호출 | `@[params]`일 때만 동작; 아니면 `` expected 1 argument, but got 0 `` | 속성을 추가하거나 필드 하나 전달 |
| `@[packed]`가 공짜라 가정 | 레이아웃이 정확히 필드 크기이고 정렬 패딩이 없음 | 레이아웃에 민감한 데이터에만 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `T{field: value}` | 이름 있는 리터럴 |
| `T{value1, value2}` | 위치 기반 리터럴, 선언 순서 |
| `T{}` | 모든 필드가 기본값 또는 영값으로 설정 |
| `&T{...}` | struct 값에 대한 참조; 표현식의 타입은 `&T` |
| `...other` | `other`의 모든 필드 복사 후 덮어쓰기 |
| `@[required]` | 모든 리터럴에서 필수 |
| `@[params]` | 마지막 struct 인자를 생략할 수 있음 |
| `@[noinit]` | 선언 모듈 밖에서는 리터럴 불가 |
| `@[packed]` | 필드 사이 패딩 없음 |
| `struct { ... }` | 익명 struct 타입 |

## 연습 문제

1. `width`와 `height`를 가진 직사각형을 모델링하고, 기본값 `1`을 주고, 한 필드만 다른 인스턴스 두 개를 출력해 보세요.
2. 갱신 문법을 사용해 `fn birthday(u User) User`를 작성한 뒤, 이전 사용자와 새 사용자를 출력해 보세요.
3. 필드 하나를 `@[required]`로 표시하고, 빈 리터럴이 실패하는 것을 확인한 뒤, 유효한 리터럴을 만들어 보세요.

## Next

[Chapter 6: Enum과 Sum Type](ch06-enums-and-sum-types.md)
