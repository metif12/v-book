# Attributes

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
