# 커스텀 에러

V의 에러 타입은 인터페이스 `IError`입니다: `msg() string`과 `code() int`를 가지면 무엇이든 에러입니다. 라이브러리는 문장 대신 데이터를 담은 구조화된 에러를 반환할 수 있고, 호출자는 메시지에 매칭하지 않고도 특정 실패가 무엇을 뜻하는지 판단할 수 있습니다.

## 기초

두 메서드를 모두 구현하는 타입은 에러입니다:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

실패할 수 있는 함수는 Result를 반환합니다: 성공 값이 없으면 `!`, 성공 값을 실으면 `!T`.

## 에러의 데이터 읽기

커스텀 에러는 `!` 함수에서 반환되는 평범한 struct 값입니다. struct이므로 호출자는 타입 검사 후 그 필드를 읽을 수 있습니다:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError`는 동적 타입을 검사하고, 분기 안에서 `err`를 그 타입으로 풀어 줍니다.

## 에러 타입에 매칭하기

`match`는 `is`의 다방향 버전입니다:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

sum type에 대한 `match`와 달리, 함수가 반환할 수 있는 모든 에러 타입을 컴파일러가 아는 것은 아닙니다 - `err`는 `IError` 인터페이스입니다. `else` 없는 `match`는 매칭되지 않은 에러에 대해 조용히 아무것도 하지 않으므로, 항상 `else`를 쓰세요:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

`after match`만 출력됩니다: `BError`는 어느 분기에도 맞지 않았고, 어떤 에러도 보고되지 않았습니다.

## 커스텀 에러 전파하기

`or { return err }`는 타입까지 포함해 에러를 그대로 전달합니다:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## 더 깊이 들어가기

**`code()`는 필수입니다.** `msg()`만 있는 struct는 에러가 아닙니다. `IError`로 캐스팅하면 정확한 메시지 - "`M` doesn't implement method `code` of interface `IError`" - 를 주지만, `!T` 함수에서 반환하면 결과 타입으로 쓸 수 없다고만 말합니다. 빈 `Error` struct를 임베드하면 코드 0인 `code()`가 제공됩니다:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()`은 `msg()`가 아닙니다.** `IError.str()`은 메시지를 반환하고, 코드가 양수이면 그것을 덧붙입니다:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()`는 빈 `Error`가 아니라 `MessageError`를 반환합니다.** `error('plain')`은 코드 0이고, 그것에 대해 `err is Error`는 거짓입니다:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**에러는 enum을 실을 수 있습니다.** 코드를 필드에서 유도하면 숫자 코드와 구조화된 데이터가 동기화된 채로 유지됩니다:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `msg()`만 있는 struct | 컴파일 에러: `code()`를 구현하지 않음 | `code()` 추가, 또는 `Error` 임베드 |
| `else` 없는 `match err` | 매칭되지 않은 에러가 조용히 무시됨 | 항상 `else` 추가 |
| `err`를 구체 타입으로 취급 | `IError`임 | `err is T` 또는 `match` 사용 |
| 데이터를 `error('...')`로 납작하게 만들기 | 구조가 사라짐 | struct를 반환 |
| `str()`이 `msg()`와 같다 기대 | `str()`은 코드를 덧붙임 | `msg()` 사용 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `IError` | 에러 인터페이스: `msg() string`, `code() int` |
| `error('message')` | 코드 0인 `MessageError` |
| `error_with_code('message', code)` | 코드를 가진 `MessageError` |
| `err.msg()`, `err.code()`, `err.str()` | 에러의 메시지, 코드, 표시 형태 |
| `err is T` | 타입 검사; 분기 안에서 `err`는 `T` |
| `match err { T { } else { } }` | 에러 타입으로 분기 |
| `struct E { Error }` | 기본 `code()` 상속 |

## 연습 문제

1. 없는 설정 파일의 경로를 담는 `ConfigError`를 작성하고,
   `load_config(path string) !` 함수에서 그것을 반환해 보세요.
2. `fn safe_div(a int, b int) ?int`와 두 호출 지점을 작성해 보세요: 하나는
   전파하고, 하나는 기본값으로 대체합니다.
3. `!string` 함수를 `?string`으로 바꾸고 각 호출 지점에서 무엇이 바뀌는지
   적어 보세요.
