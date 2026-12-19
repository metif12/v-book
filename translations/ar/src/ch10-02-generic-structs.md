# Generic Structs

يمكن للـ struct حمل معاملات نوع أيضاً، والدوال المرتبطة تكررها:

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

يجب كتابة نوع العنصر في موقع البناء: `Stack{}` لا يستطيع
استنتاج `T` من لا شيء.

يمكن للـ struct أن يحمل عدة معاملات، والدالة المرتبطة تراها كلها:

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
