# Functions as Values

함수 타입은 시그니처처럼 씁니다 - `fn (int) int`는 "`int`를 받아 `int`를 반환하는 함수"입니다:

```v
fn double(x int) int {
    return x * 2
}

fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn main() {
    println(apply(double, 21))
}
```
```output
42
```

## 익명 함수

함수 리터럴에는 이름이 없습니다:

```v
fn main() {
    add := fn (a int, b int) int {
        return a + b
    }
    println(add(2, 3))
}
```
```output
5
```
