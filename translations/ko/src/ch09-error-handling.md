# Chapter 9: 에러 처리

대부분의 언어에서 실패는 예외입니다: 스택을 풀어 올라가며 어디에든 착지할 수 있습니다. V에서 실패는 값이고, 호출자가 그것을 처리해야 합니다. 두 가지 모양이 있습니다:

- **Option** `?T` - `T` 또는 `none`. 유용한 답이 "아무것도 없음"뿐일 때 쓰세요.
- **Result** `!T` - `T` 또는 에러. 무언가 잘못됐고 호출자가 이유를 알고 싶을 수 있을 때 쓰세요.

컴파일러가 둘 다 추적하므로, 처리하거나 전파하지 않고는 실패하는 호출의 값을 쓸 수 없습니다. 이 장은 두 타입, 그것들을 처리하는 `or` 블록, 그리고 자신만의 에러 타입을 정의하는 방법을 다룹니다. 세 절이 각 부분을 자세히 파고듭니다.

## 기초

옵션 함수는 값을 반환하거나 `none`을 반환합니다:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

결과 함수는 값을 반환하거나 에러를 반환합니다:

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

## 두 모양, 하나의 아이디어

| | Option `?T` | Result `!T` |
|---|---|---|
| 성공 값 | `T` | `T` |
| 실패 값 | `none` | `IError` |
| 전파 방법 | `?` | `!` |
| 처리 방법 | `or { }`, `if` 가드 | `or { }`, `if` 가드 |

처리 문법은 둘 다 같습니다. 다른 것은 실패 값입니다: `none`은 아무 정보도 담지 않고, 에러는 메시지와 코드를 담습니다.

## 실패 처리하기

`or { }`가 일꾼입니다. 블록은 실패할 때만 실행되고, 마지막 표현식이 폴백 값입니다:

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

블록은 값을 만들어 내는 대신 함수를 떠날 수도 있습니다:

- `or { return }` - 반환 값이 없는 함수에서 포기합니다.
- `or { return none }` - `?T` 함수에서 실패를 `none`으로 바꿉니다.
- `or { return err }` - `!T` 함수에서 실패를 그대로 전달합니다.
- `or { panic(err) }` - 실패가 복구 불가능할 때 중단합니다.

`if` 가드는 성공 시 값을 풀고, 실패에는 자체 분기를 줍니다:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## 전파하기

옵션 함수 안에서 호출 뒤의 `?`는 `none`을 위로 반환합니다. 결과 함수 안에서 `!`는 에러를 위로 반환합니다:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?`는 옵션만, `!`는 결과만 전파합니다. 컴파일러는 호출자가 맞는 타입을 반환하는지 검사합니다.

## 더 깊이 들어가기

- **`err`에는 스코프가 있습니다.** `or` 블록이나 `if` 가드의 `else` 분기 안에서만 존재합니다. `IError`이고, `msg()`와 `code()`를 가집니다.
- **`main`은 실패할 수 없습니다.** `fn main() !`은 컴파일 에러입니다 ("function `main` cannot return values"). 그러니 `main` 안에서 결과를 처리하세요.
- **옵션은 불리언이 아닙니다.** `x`가 `?int`일 때 `if x`는 컴파일 에러입니다; `if x != none`, `if` 가드, 또는 `or`를 쓰세요.
- **`match`는 풀어 주지 않습니다.** `match opt { none { } else { } }`에서 `else` 분기는 여전히 값이 아니라 옵션을 들고 있습니다.
- **채널은 실패를 실을 수 있습니다.** `ch.close(error('producer stopped'))`는 버퍼가 비워진 뒤 `<-ch or { }`가 그 에러를 `err`로 노출하게 합니다.

처리할 수 없는 실패는 프로그래머의 실수이고, `panic`이 그것에 맞는 도구입니다: 불가능한 상태, 깨진 불변식. 호출자가 합리적으로 복구할 수 있는 모든 것에는 에러를 반환하세요: 없는 파일, 잘못된 입력, 실패한 요청. 표준 라이브러리 I/O는 에러를 반환합니다; `panic`은 절대 일어나면 안 되는 상태를 위해 남겨 두세요.

## 흔한 실수

| 실수 | 무슨 일이 일어나는가 | 해결 |
|---|---|---|
| `f`가 `!T`나 `?T`를 반환하는데 `x := f()` | 컴파일 에러: 호출에 `or` 블록이나 `!`/`?`가 필요 | `or { ... }` 추가 또는 전파 |
| 결과를 문장으로 버리기 | 경고: `or` 블록이나 `!`가 있어야 함 | 처리하기 |
| `x`가 `?int`인데 `if x` | 컴파일 에러: 불리언이 아닌 `?int`를 if 조건으로 사용 | `if x != none`, 또는 `if` 가드 |
| `or { none }` | 컴파일 에러: `or` 블록은 `T` 타입 값을 제공해야 함 | `or { return none }` |
| Result에 `r()?` | 폐기 예정 에러: Result를 Option처럼 전파 | `r()!` 사용 |
| Option에 `o()!` | 컴파일 에러: Result를 전파하려면 호출이 Result를 반환해야 함 | `o()?` 또는 `or` 사용 |
| `fn main() !` | 컴파일 에러: `main`은 값을 반환할 수 없음 | `main` 안에서 에러 처리 |
| `or`/`else` 밖에서 `err` 사용 | 정의되지 않은 이름 | 코드를 블록 안으로 옮기기 |

## 레퍼런스

| 형태 | 의미 |
|---|---|
| `?T` | Option: `T` 또는 `none` |
| `!T` | Result: `T` 또는 `IError` |
| `!` | 성공 값이 없는 Result |
| `none` | 값의 부재 |
| `error('message')` | 메시지를 가진 에러 값 |
| `error_with_code('message', code)` | 메시지와 코드를 가진 에러 값 |
| `x or { fallback }` | 풀거나, 블록 실행 |
| `x?` | `none` 전파 (호출자는 `?T` 반환) |
| `x!` | 에러 전파 (호출자는 `!T` 반환) |
| `if x := f() { } else { }` | 성공 분기에서 풀기 |
| `if x != none { }` | 옵션 검사, 분기 안에서는 풀림 |
| `err` | `or`/`else` 안의 실패 |
| `err.msg()`, `err.code()` | 에러의 메시지와 코드 |

## 연습 문제

1. 홀수 `n`에 `none`을 반환하는 `half(n int) ?int`를 작성해 보세요. 한 번은
   `or { 0 }`으로, 한 번은 `or { return }`으로 호출해 보세요.
2. `os.read_file`을 감싸는 `read_text(path string) !string`을 작성해 보세요.
   `or { panic(err) }`과 폴백 문자열로 호출해 보세요.
3. `?int` 함수 안에서 `!int` 함수를 호출해 보세요. 컴파일러 에러를 읽고,
   `or { return none }`으로 고쳐 보세요.

이 장의 나머지는 각 조각을 차례로 다룹니다:
[Option 타입](ch09-01-option-type.md), [Result 타입](ch09-02-result-type.md),
그리고 [커스텀 에러](ch09-03-custom-errors.md).
