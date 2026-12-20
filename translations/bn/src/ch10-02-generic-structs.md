# জেনেরিক স্ট্রাক্ট

struct-ও টাইপ প্যারামিটার বহন করতে পারে, আর মেথড সেগুলো পুনরাবৃত্তি করে:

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

এলিমেন্ট টাইপ নির্মাণের জায়গায় লিখতে হবে: `Stack{}` কিছু না থেকে `T`
অনুমান করতে পারে না।

একটি struct-এ কয়েকটি প্যারামিটার থাকতে পারে, আর একটি মেথড সবগুলো দেখে:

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
