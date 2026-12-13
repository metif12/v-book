# Chapter 10: 제네릭

제네릭은 어떤 타입에도 동작하는 코드를 작성하게 해 줍니다. 타입 매개변수 - `[T]`의 `T` - 는 호출자가 고른 구체 타입을 나타내므로, `Stack` 정의 하나가 정적 타입을 포기하지 않고 `Stack[int]`, `Stack[string]` 그리고 다른 모든 원소 타입에 쓰입니다.

V는 제네릭을 컴파일 시점에 해석합니다. 사용하는 타입마다 컴파일러는 코드의 구체 버전을 만들어 냅니다 - `max[int]`와 `max[f64]`를 호출하는 프로그램의 C 출력에는 타입별로 하나씩, 두 개의 별도 함수가 들어 있습니다.

## 기초

제네릭 함수는 타입 매개변수를 대괄호로 선언합니다:

```v
fn max[T](a T, b T) T {
    return if a > b { a } else { b }
}

fn main() {
    println(max(3, 7))
    println(max(3.14, 2.71))
    println(max('apple', 'pear'))
    println(max[int](3, 7))
}
```
```output
7
3.14
pear
7
```

`T`는 인자에서 추론되므로 `max(3, 7)`은 `max[int]`입니다. 타입을 직접
지정할 수도 있습니다: `max[int](3, 7)`.

## 제네릭 struct

struct도 타입 매개변수를 가질 수 있고, 메서드는 그것을 반복합니다:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

원소 타입은 생성 지점에서 써야 합니다: `Stack{}`은 아무것도 없는 데서 `T`를
추론할 수 없습니다.

struct는 여러 매개변수를 가질 수 있고, 메서드는 그 전부를 봅니다:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```

## 타입 매개변수가 할 수 있는 것

V에는 제약 문법이 없습니다: `fn sum[T: int]`는 문법 에러입니다. 대신 `T`는
그것을 구체화하는 타입들이 지원하는 것을 무엇이든 할 수 있습니다:

- 연산자: `>`는 `int`, `f64`, `string`에 동작하므로 `max[T]`는 그들에
  동작합니다. `>`가 없는 struct는 구체화 시점에 실패합니다.
- 메서드: 제네릭 함수는 호출되는 모든 타입이 그것을 가지고 있다면 `T`의
  메서드를 호출할 수 있습니다:

```v
struct User {
    name string
}

fn (u User) hello() string {
    return 'hi ${u.name}'
}

fn greet[T](x T) string {
    return x.hello()
}

fn main() {
    println(greet(User{name: 'V'}))
}
```
```output
hi V
```

- 변환과 리플렉션: `T(0)`은 리터럴을 변환하고(숫자 타입의 경우), `T.name`은
  컴파일 시점의 타입 이름입니다:

```v
fn sum[T](items []T) T {
    mut total := T(0)
    for item in items {
        total += item
    }
    return total
}

fn describe[T](x T) string {
    return '${T.name}: ${x}'
}

fn main() {
    println(sum([1, 2, 3]))
    println(sum([1.0, 2.0, 3.0]))
    println(describe(1))
    println(describe('hi'))
}
```
```output
6
6.0
int: 1
string: hi
```

- 컴파일 시점 분기: `$if T is int`는 구체화마다 해석됩니다:

```v
fn kind[T](x T) string {
    $if T is int {
        return 'int ${x}'
    } $else $if T is string {
        return 'string ${x}'
    } $else {
        return 'other'
    }
}

fn main() {
    println(kind(1))
    println(kind('hi'))
    println(kind(1.5))
}
```
```output
int 1
string hi
other
```

## 더 깊이 들어가기

**추론은 인자에서 작동하고, 왼쪽에서 작동하지 않습니다.** `Stack{}`은
"could not infer generic type `T` in generic struct `Stack[T]`"로
실패합니다; `Stack[int]{}`을 쓰세요.

**제네릭 함수는 합성됩니다.** 함수는 다른 함수를 받을 수 있고, 타입
매개변수가 흘러갑니다:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**제네릭 맵 헬퍼에는 매개변수가 두 개 필요합니다.** 키와 값 타입은
독립적입니다:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**메서드는 자체 매개변수를 추가할 수 있습니다.** 리시버의 `T`와 메서드의
`U`는 별개입니다:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**제네릭 struct는 옵션을 담을 수 있습니다**, 컨테이너가 빈 슬롯을 표현하는
방식입니다:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**다른 제네릭 형태도 있습니다**: 인터페이스(`interface Speaker[T]`), sum
type 별칭(`type Value[T] = Foo | Bar`), 일반 별칭(`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**제네릭 struct에 대한 리플렉션**은 컴파일 시점에 쓸 수 있습니다:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `Stack{}` | 컴파일 에러: 제네릭 타입 `T`를 추론할 수 없음 | `Stack[int]{}` |
| `fn f[T: int]` | 문법 에러: 예상치 못한 토큰 `:` | V에는 제약이 없음; 필요한 연산을 쓰기 |
| struct `T`에 `a > b` | 구체화 시점 컴파일 에러 | 타입에 그 연산을 주거나 다른 타입 사용 |
| `hello()` 없는 `T`에 `x.hello()` 호출 | 구체화 시점 컴파일 에러 | 그것을 구현한 타입만 넘기기 |
| struct 리터럴에서 타입 빠뜨리기 | 추론 에러 | `Stack[int]{}` 작성 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `fn f[T](x T) T` | 제네릭 함수 |
| `f[int](x)` | 명시적 구체화 |
| `struct S[T] { }` | 제네릭 struct |
| `S[int]{}` | 그것을 구체화 |
| `fn (s S[T]) m() T` | 제네릭 struct의 메서드 |
| `fn (s S[T]) m[U](...)` | 자체 매개변수를 가진 메서드 |
| `interface I[T] { }` | 제네릭 인터페이스 |
| `type L[T] = []T` | 제네릭 별칭 |
| `T(0)`, `sizeof(T)`, `T.name` | 제네릭 코드 안의 연산 |
| `$if T is int { }` | 컴파일 시점 타입 분기 |
| `$for field in T.fields { }` | 컴파일 시점 필드 리플렉션 |

## 연습 문제

1. `min[T]`을 작성하고 `int`, `f64`, `string` 값으로 호출해 보세요.
2. `push`와 `pop() ?T`를 가진 제네릭 `Queue[T]`를 작성하고, `none`을 반환할 때까지 비워 보세요.
3. `==`를 사용해 `contains[T](items []T, x T) bool`을 작성해 보세요. 어떤 타입으로 호출할 수 있고, 왜 그럴까요?
