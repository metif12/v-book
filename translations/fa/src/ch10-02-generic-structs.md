# ساختارهای generic

یک struct هم می‌تواند پارامتر نوع داشته باشد، و متدها آن‌ها را تکرار می‌کنند:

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

نوع عنصر باید در محل ساخت نوشته شود: `Stack{}` نمی‌تواند `T` را از هیچ استنتاج کند.

یک struct می‌تواند چند پارامتر داشته باشد و یک متد همه را می‌بیند:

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
