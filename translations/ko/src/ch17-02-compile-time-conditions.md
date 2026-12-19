# Compile-time Conditions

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
