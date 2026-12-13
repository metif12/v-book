# Result 타입

Result는 실패를 실을 수 있는 값입니다: `!T`는 `T`이거나 에러입니다. 예외와 달리 에러는 호출자에게 반환되는 평범한 값이므로, 스택을 푸는 것도 없고 여러분의 코드를 지나쳐 던져지는 것도 없습니다. 컴파일러가 그것을 보게 만듭니다.

## 기초

`!T`를 반환하는 함수는 값을 반환하거나 에러를 반환합니다:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

`or` 블록은 실패 시 실행됩니다. 여기서는 실패 분기가 출력하고 반환하므로, 성공 경로는 `n`을 그대로 쓸 수 있습니다.

## 에러 값

`or` 블록 안에서 실패는 `err`로 쓸 수 있고, 메시지와 숫자 코드를 가진 `IError`입니다:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')`는 코드 0인 에러를 만들고, `error_with_code`는 둘 다 설정합니다. 표준 라이브러리에서 오는 에러도 종종 코드를 싣습니다 - 없는 파일에 대한 `os` 에러는 코드 2입니다.

파서가 만든 메시지와 함께, 현실적인 실패 경로:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## 실패 처리하기

`or` 블록은 폴백 값을 만들어 낼 수 있습니다:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

함수를 떠날 수도 있습니다: `or { return err }`는 실패를 그대로 전달하고, `or { panic(err) }`는 중단합니다.

`if` 가드는 성공 시 풀고, `else` 분기에는 `err`가 있습니다:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## 전파하기

호출 뒤의 `!`는 에러를 호출자에게 반환합니다:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }`는 같은 일을 명시적으로 하며, 그 사이에 코드를 실행해야 할 때의 관용구입니다:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## 더 깊이 들어가기

**Result는 값을 싣지 않을 수 있습니다.** `!`만 쓰면 "실패할 수 있고, 성공 시 아무것도 없음"입니다 - 검증이나 쓰기의 모양:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Result는 여러 값을 실을 수 있습니다.** `!(int, int)`는 쌍 또는 에러이고, `or`는 쌍을 제공합니다:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main`은 Result를 반환할 수 없습니다.** `fn main() !`는 컴파일 에러입니다: `main`은 값을 반환할 수 없습니다. `main` 안에서 실패를 처리하세요.

**`?`와 `!`는 서로 바꿔 쓸 수 없습니다.** 결과 호출에 `?`를 쓰는 것은 폐기 예정입니다 - 컴파일러는 "propagating a Result like an Option is deprecated, use `r(n)!`"라고 말합니다. 옵션 호출에 `!`를 쓰는 것은 컴파일 에러입니다 ("to propagate a Result, the call must also return a Result type").

**채널은 닫힐 때 실패를 보고할 수 있습니다.** `ch.close(error('...'))`는 채널에 에러를 저장합니다; 버퍼가 비워지면 그로부터 읽기가 `or` 블록을 그 에러가 `err`에 담긴 채로 실행합니다:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `f`가 `!T`를 반환하는데 `x := f()` | 컴파일 에러: 호출에 `or` 블록이나 `!`가 필요 | `or { ... }` 또는 `!` 추가 |
| 결과를 문장으로 버리기 | 경고: `or` 블록이나 `!`가 있어야 함 | 처리하기 |
| Result에 `r()?` | 폐기 예정 에러 | `r()!` |
| Option에 `o()!` | 컴파일 에러: 호출이 Result를 반환해야 함 | `o()?` 또는 `or` |
| `fn main() !` | 컴파일 에러: `main`은 값을 반환할 수 없음 | `main` 안에서 에러 처리 |
| `or`/`else` 밖에서 `err` 사용 | 정의되지 않은 이름 | 코드를 블록 안으로 옮기기 |
| `!T` 호출에 값을 내지 않는 `or` 블록 | 컴파일 에러: 블록이 `T`를 제공해야 함 | 값을 반환하거나 `return`/`panic` |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `!T` | `T` 또는 `IError` |
| `!` | 실패할 수 있음, 성공 값 없음 |
| `error('message')` | 코드 0인 에러 |
| `error_with_code('message', code)` | 코드를 가진 에러 |
| `x or { fallback }` | 풀거나, 폴백 사용 |
| `x or { return err }` | 풀거나, 전파 |
| `x or { panic(err) }` | 풀거나, 중단 |
| `x!` | 에러 전파 (호출자는 `!T` 반환) |
| `if x := f() { } else { }` | 풀기; `else`에서 `err` 사용 가능 |
| `err.msg()`, `err.code()` | 에러의 메시지와 코드 |
| `!(A, B)` | 여러 값을 가진 Result |

## 연습 문제

1. `b == 0`일 때 `error('division by zero')`를 반환하는
   `safe_div(a int, b int) !int`을 작성해 보세요. 한 번은 기본값으로, 한 번은
   `return err`로 처리해 보세요.
2. `!(int, int)` 함수를 작성하고 `or` 블록에서 구조 분해해 보세요.
3. 채널을 열고 `error('stopped')`로 닫은 뒤, 수신의 `or` 블록에서 메시지를
   출력해 보세요.

## 다음

[커스텀 에러](ch09-03-custom-errors.md)
