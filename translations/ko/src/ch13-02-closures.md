# Closures

클로저는 바깥의 변수를 사용하는 함수입니다. V는 그 변수들을 `fn` 뒤 대괄호에 나열하라고 요구합니다:

```v
fn main() {
    mut count := 0
    inc := fn [mut count] () int {
        count++
        return count
    }
    println(inc())
    println(inc())
    println(count)
}
```
```output
1
2
0
```

캡처는 **복사**입니다. `inc`는 자기 자신의 `count`를 소유하고 그것을 증가시키므로 1과 2를 출력합니다 - 반면 `main`의 `count`는 여전히 0입니다. 캡처는 상태를 거꾸로 공유하지 않습니다.

반환된 클로저는 캡처한 복사를 살려 둡니다:

```v
fn make(start int) fn () int {
    mut n := start
    return fn [mut n] () int {
        n++
        return n
    }
}

fn main() {
    c := make(10)
    println(c())
    println(c())
}
```
```output
11
12
```
