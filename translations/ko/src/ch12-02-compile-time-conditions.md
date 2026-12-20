# 컴파일 타임 조건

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
## 제네릭 코드에서의 `$if`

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

## `$d`로 `-d` 값 읽기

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

