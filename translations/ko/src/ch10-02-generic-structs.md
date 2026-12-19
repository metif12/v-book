# Generic Structs

struct도 타입 매개변수를 가질 수 있고, 메서드는 그것을 반복합니다:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) pop() ?T {
    if s.items.len == 0 {
        return none
    }
    return s.items.pop()
}

fn main() {
    mut s := Stack[int]{}
    s.push(1)
    s.push(2)
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
    println(s.pop() or { -1 })
}
```
```output
2
1
-1
```

원소 타입은 생성 지점에서 써야 합니다: `Stack{}`은 아무것도 없는 데서 `T`를
추론할 수 없습니다.

struct는 여러 매개변수를 가질 수 있고, 메서드는 그 전부를 봅니다:

```v
struct Pair[A, B] {
    first  A
    second B
}

fn (p Pair[A, B]) describe() string {
    return '${p.first} and ${p.second}'
}

fn main() {
    p := Pair[int, string]{first: 1, second: 'one'}
    println(p.describe())
}
```
```output
1 and one
```
