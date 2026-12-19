# Generic Functions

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
