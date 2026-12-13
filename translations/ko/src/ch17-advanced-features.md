# Chapter 17: 고급 기능

V의 대부분은 평범한 코드입니다: 값, 함수, 제어 흐름. 이 장은 그 위의 층 - 프로그램이 아직 컴파일되는 동안 실행되는 언어의 부분들 - 을 다룹니다. 어트리뷰트는 컴파일러에게 선언에 대한 무언가를 알려 주고, `$if`와 `$for`는 프로그램이 무엇을 담을지 결정하며, 연산자 오버로딩과 컴파일 시점 리플렉션은 타입이 스스로를 설명하게 합니다. 잘 쓰면 중복을 없애고 런타임 비용이 들지 않습니다.

## 기초

### 어트리뷰트

어트리뷰트는 선언 바로 앞에 `@[...]`로 쓰는 컴파일러 지시입니다. 그 선언에만 적용되고, 여러 개는 `;`로 결합할 수 있습니다.

`@[deprecated]`는 항목을 오래된 것으로 표시합니다. 컴파일러는 그것이 아직 쓰이는 곳마다 경고하고, 인자를 주면 이유가 추가됩니다:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

경고는 stderr로 나가는 컴파일 시점 메시지입니다 - 프로그램은 여전히 실행됩니다.

`@[inline]`은 C 컴파일러에게 작은 함수를 호출 지점에 붙여 넣으라고 요청하며, 더 큰 바이너리를 대가로 호출 오버헤드를 없앱니다:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]`는 위험한 일을 하는 함수로 표시합니다. 호출자는 `unsafe` 블록 안에서 호출하지 않으면 경고를 받습니다:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### 컴파일 시점 조건: `$if`

`$if`는 컴파일러가 평가하고 제거하는 `if`입니다. 거짓인 분기는 전혀 컴파일되지 않으므로, 다른 플랫폼에만 존재하는 코드를 담아도 됩니다.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug`는 `v -g`가 설정하는 플래그입니다. `custom ?`은 여러분만의 플래그입니다: `?`는 "`-d custom`이 넘겨졌나?"를 뜻하므로, `v -d custom run main.v`가 그 분기를 뒤집습니다. 같은 형태가 내장 플래그에도 동작합니다 - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - 전체 목록은 레퍼런스 절에 있습니다.

### 컴파일 시점 루프: `$for`

`$for`는 컴파일러가 아는 소스의 항목마다 본문을 펼칩니다. 일상적인 두 소스는 컴파일 시점 문자열의 조각과 enum의 값입니다:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

각 반복은 생성된 코드입니다: `segment`는 자기 스코프의 문자열 리터럴이고, `$if`는 각각에 대해 따로 결정됩니다.

## 더 깊이 들어가기

### 제네릭 코드에서의 `$if`

제네릭 함수 안에서 타입 매개변수 `T`는 컴파일 시점에 알려지므로, `$if T is ...`가 한 함수가 타입마다 다른 본문을 갖게 합니다 - 인터페이스도, 런타임 타입 검사도 없이:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### `$d`로 `-d` 값 읽기

`-d` 플래그는 값을 실을 수 있고, `$d('name', default)`가 컴파일 시점에 그것을 읽습니다. 타입은 기본값을 따릅니다:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v`는 `level = 3`을 출력하고, 플래그가 없으면 기본값이 쓰입니다.

### 빌드에 의존하는 어트리뷰트

`@[if condition]`은 조건이 성립할 때만 선언을 컴파일하며, 디버그 전용 헬퍼가 디버그 빌드에는 있고 릴리스 빌드에서는 사라지는 방식입니다:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

아무것도 반환하지 않는 함수만 `@[if]`를 달 수 있습니다. 호출자가 존재하지 않을 수 있는 값을 쓸 수는 없기 때문입니다.

### 컴파일 시점 리플렉션

모든 struct는 컴파일러가 읽을 수 있는 메타데이터를 가집니다: 필드의 이름과 타입, 그리고 그것들에 쓰인 어트리뷰트. `$for field in T.fields`가 그 메타데이터를 순회하고, `$if field.typ is ...`가 그것을 좁힙니다.

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)`은 컴파일 시점 이름으로 필드에 접근하는 것입니다. 문자열 보간 밖에서만 동작합니다 - 먼저 지역 변수에 대입하세요.

같은 기계가 모든 필드에 대해 한 번 검증 코드를 작성합니다:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

루프는 컴파일 시점에 사라집니다: 완성된 프로그램에는 세 필드에 대해 펼쳐진 검사가 들어 있고, 런타임에 메타데이터를 들여다보는 것은 없습니다.

sum type도 같은 방식으로 변형을 노출합니다:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

메서드도 리플렉션할 수 있습니다. `$method()`는 루프가 현재 보고 있는 메서드를 호출합니다:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### 연산자 오버로딩

V는 연산자 오버로딩에 일부러 보수적이지만, 사용자 정의 타입에 대해 짧은 연산자 목록은 허용합니다. 연산자는 이름이 연산자인 메서드입니다:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+`를 정의하면 `+=`도 생성되고, `==`와 `<`를 정의하면 `!=`, `>`, `<=`, `>=`가 생성됩니다 - 그래서 그 네 개는 직접 쓸 수 없습니다:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

인덱싱은 `[]`로, 인덱스를 통한 대입은 `[]=`로 오버로드합니다:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| 값을 반환하는 함수에 `@[if debug]` | 컴파일 에러: 값을 반환하지 않는 함수만 `@[if debug]` 태그를 가질 수 있음 | 매개변수로 반환하거나 `$if`를 본문 안으로 옮기기 |
| `$for x in some_array` | 본문이 조용히 한 번도 실행되지 않음 - `$for`는 런타임 루프가 아님 | 배열에는 일반 `for` 사용 |
| `println('${u.$(field.name)}')` | 파싱 에러: 예상치 못한 토큰 `${`, 이름 기대 | 지역 변수로 읽기: `value := u.$(field.name)` |
| `>`나 `!=` 정의하기 | 컴파일 에러: `==`와 `<`에서 자동 생성됨 | `==`와 `<`를 정의 |
| `unsafe` 밖에서 `@[unsafe]` 함수 호출 | 경고: `unsafe` 블록에서 호출해야 함 | 호출을 `unsafe { }`로 감싸기 |
| `$if sizeof(int) == 1` | 컴파일 에러: 조건을 컴파일 시점에 평가할 수 없음 | 런타임 `if`를 쓰거나, 지원되는 `$if` 안에서 `$compile_error` 사용 |

## 레퍼런스

### 어트리뷰트

| 어트리뷰트 | 효과 |
|---|---|
| `@[deprecated]` | 선언이 쓰이는 곳에서 경고 |
| `@[deprecated: 'reason']` | 같음, 경고에 이유 포함 |
| `@[inline]` / `@[noinline]` | C 컴파일러에게 인라인(또는 인라인하지 않기) 요청 |
| `@[unsafe]` | 함수를 unsafe로 표시; `unsafe` 밖의 호출자에게 경고 |
| `@[if flag]` | `flag`가 성립할 때만 선언 컴파일; 함수는 아무것도 반환하지 않아야 함 |
| `@[direct_array_access]` | 함수 안의 배열 인덱스를 신뢰하고 경계 검사 생략 |
| `@[heap]` | struct를 항상 힙에 할당 ([Chapter 18](ch18-memory-management.md) 참조) |
| `@[packed]` | 패딩 없이 struct 필드 배치 ([Chapter 18](ch18-memory-management.md) 참조) |

### 컴파일 시점 형태

| 형태 | 의미 |
|---|---|
| `$if cond { } $else { }` | 맞는 분기만 컴파일 |
| `$if flag ? { }` | `-d flag`로 분기 |
| `$if cond { a } $else { b }` | 같음, 표현식으로 |
| `$for field in T.fields` | struct 필드 위에서 펼치기 |
| `$for e in T.values` | enum 값 위에서 펼치기 |
| `$for v in T.variants` | sum type 변형 위에서 펼치기 |
| `$for m in T.methods` | 메서드 위에서 펼치기 |
| `$for a in T.attributes` | 선언 어트리뷰트 위에서 펼치기 |
| `$for part in 'a/b'.split('/')` | 컴파일 시점 문자열 분할 위에서 펼치기 |
| `$d('name', default)` | `-d name=value`의 값 읽기 |
| `$(field.name)` | 리플렉션된 이름으로 필드 접근 |
| `$method(args)` | 리플렉션된 이름으로 메서드 호출 |
| `$embed_file(path)` | 컴파일 시점에 파일을 실행 파일에 임베드 |
| `$compile_error('msg')` / `$compile_warn('msg')` | 컴파일 중단 / 경고 |

### `$if` 조건

| 조건 | 참일 때 |
|---|---|
| `windows`, `linux`, `macos` | 그 OS를 위한 빌드 |
| `x64` | 64비트 타깃을 위한 빌드 |
| `debug` | `-g`로 빌드됨 |
| `test` | `v test`로 빌드됨 |
| `prealloc` | `-prealloc`으로 빌드됨 |
| `autofree` | `-autofree`로 빌드됨 |
| `ownership` | `-ownership`으로 빌드됨 |
| `gcboehm` | Boehm 컬렉터 사용 중 |
| `vgc` | V 자체 컬렉터 사용 중 |
| `myflag ?` | `-d myflag`로 빌드됨 |

### 오버로드할 수 있는 연산자

| 연산자 | 메서드 형태 | 참고 |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | 복합 대입이 생성됨 |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=`와 `!=`가 생성됨 |
| `[]` | `fn (a T) [] (i int) E` | 인덱스 읽기 |
| `[]=` | `fn (mut a T) []= (i int, v E)` | 인덱스 쓰기 |

## 연습 문제

1. 함수 주위에 `@[deprecated: 'use area2']` 래퍼를 작성하고, 호출한 뒤 경고를 읽어 보세요.
2. `$if T is int { ... } $else $if T is f64 { ... }`를 사용해 숫자 `T`에 대해서만 컴파일되는 `fn sum[T](values []T) T`를 작성해 보세요.
3. `$for field in Config.fields`로 빈 문자열을 거부하는 `validate` 메서드를 추가하고, 루프가 출력하는 `@[json: 'name']` 어트리뷰트를 한 필드에 붙여 보세요.

## 다음

[Chapter 18: 메모리 관리](ch18-memory-management.md)
