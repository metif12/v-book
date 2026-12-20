# অধ্যায় 10: জেনেরিক্স

জেনেরিক্স আপনাকে যেকোনো টাইপের সাথে কাজ করা কোড লিখতে দেয়। একটি টাইপ প্যারামিটার - `[T]`-এর `T` - কলারের বেছে নেওয়া কংক্রিট টাইপ বোঝায়, ফলে একটি `Stack` সংজ্ঞা `Stack[int]`, `Stack[string]` আর বাকি প্রতিটি এলিমেন্ট টাইপে কাজ করে, স্ট্যাটিক টাইপিং না ছেড়েই।

V কম্পাইল টাইমে জেনেরিক্স রিজলভ করে। আপনি যে প্রতিটি টাইপ ব্যবহার করেন তার জন্য কম্পাইলার কোডের একটি কংক্রিট সংস্করণ তৈরি করে - `max[int]` আর `max[f64]` কল করা প্রোগ্রামের C আউটপুটে দুটি আলাদা ফাংশন থাকে, প্রতি টাইপে একটি।

## এই অধ্যায়ে

- [জেনেরিক ফাংশন](ch10-01-generic-functions.md)
- [জেনেরিক স্ট্রাক্ট](ch10-02-generic-structs.md)
- [টাইপ প্যারামিটার](ch10-03-type-parameters.md)
- [জেনেরিক্স এবং কম্পটাইম](ch10-04-by-example-generics-and-comptime.md)

## আরও গভীরে

**ইনফারেন্স আর্গুমেন্ট থেকে হয়, বাম দিক থেকে নয়।** `Stack{}` ব্যর্থ হয় "could not infer generic type `T` in generic struct `Stack[T]`" দিয়ে; লিখুন `Stack[int]{}`।

**জেনেরিক ফাংশন একসাথে মেশে।** একটি ফাংশন আরেকটি ফাংশন নিতে পারে, আর টাইপ প্যারামিটার ভেতর দিয়ে প্রবাহিত হয়:

```v
fn map_items[T, U](items []T, f fn (T) U) []U {
    mut out := []U{cap: items.len}
    for item in items {
        out << f(item)
    }
    return out
}

fn main() {
    println(map_items([1, 2, 3], fn (x int) string { return 'n${x}' }))
}
```
```output
['n1', 'n2', 'n3']
```

**জেনেরিক ম্যাপ helper-এ দুই প্যারামিটার লাগে।** কী আর মান টাইপ স্বাধীন:

```v
fn get_or[K, V](m map[K]V, key K, fallback V) V {
    return m[key] or { fallback }
}

fn main() {
    m := {
        'a': 1
        'b': 2
    }
    println(get_or(m, 'a', 0))
    println(get_or(m, 'z', 0))
}
```
```output
1
0
```

**মেথড নিজের প্যারামিটার যোগ করতে পারে।** receiver-এর `T` আর মেথডের
`U` আলাদা:

```v
struct Stack[T] {
mut:
    items []T
}

fn (mut s Stack[T]) push(item T) {
    s.items << item
}

fn (mut s Stack[T]) map[U](f fn (T) U) []U {
    mut out := []U{}
    for item in s.items {
        out << f(item)
    }
    return out
}

fn main() {
    mut s := Stack[int]{}
    s.push(2)
    s.push(3)
    println(s.map(fn (x int) string { return x.str() }))
}
```
```output
['2', '3']
```

**জেনেরিক struct option ধরে রাখতে পারে**, এভাবেই কন্টেইনার খালি স্লট প্রকাশ করে:

```v
struct Box[T] {
    value ?T
}

fn main() {
    b := Box[int]{}
    println(b.value or { -1 })
    c := Box[int]{value: 5}
    println(c.value or { -1 })
}
```
```output
-1
5
```

**অন্য জেনেরিক রূপও আছে**: interface (`interface Speaker[T]`), sum type
alias (`type Value[T] = Foo | Bar`), আর সাধারণ alias (`type List[T] = []T`):

```v
type List[T] = []T

fn main() {
    x := List[int]([7, 8])
    println(x[0])
}
```
```output
7
```

**জেনেরিক struct-এর উপর reflection** কম্পাইল টাইমে পাওয়া যায়:

```v
struct User {
    name string
    age  int
}

fn fields[T](x T) {
    $for field in T.fields {
        println(field.name)
    }
}

fn main() {
    fields(User{name: 'V', age: 3})
}
```
```output
name
age
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `Stack{}` | কম্পাইল এরর: could not infer generic type `T` | `Stack[int]{}` |
| `fn f[T: int]` | সিনট্যাক্স এরর: unexpected token `:` | V-তে constraint নেই; যা দরকার সেই অপারেশন ব্যবহার করুন |
| struct `T`-এ `a > b` | ইনস্ট্যান্টিয়েশনে কম্পাইল এরর | টাইপকে অপারেশনটি দিন, বা অন্য টাইপ ব্যবহার করুন |
| `hello()` ছাড়া `T`-এ `x.hello()` কল | ইনস্ট্যান্টিয়েশনে কম্পাইল এরর | শুধু যে টাইপ ইমপ্লিমেন্ট করে তা দিন |
| struct লিটারালে টাইপ ভোলা | ইনফারেন্স এরর | লিখুন `Stack[int]{}` |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `fn f[T](x T) T` | একটি জেনেরিক ফাংশন |
| `f[int](x)` | স্পষ্ট ইনস্ট্যান্টিয়েশন |
| `struct S[T] { }` | একটি জেনেরিক struct |
| `S[int]{}` | এটি ইনস্ট্যান্টিয়েট |
| `fn (s S[T]) m() T` | জেনেরিক struct-এর মেথড |
| `fn (s S[T]) m[U](...)` | নিজের প্যারামিটারসহ মেথড |
| `interface I[T] { }` | একটি জেনেরিক interface |
| `type L[T] = []T` | একটি জেনেরিক alias |
| `T(0)`, `sizeof(T)`, `T.name` | জেনেরিক কোডের ভিতরের অপারেশন |
| `$if T is int { }` | কম্পাইল-টাইম টাইপ শাখা |
| `$for field in T.fields { }` | কম্পাইল-টাইম ফিল্ড reflection |

## অনুশীলনী

1. `min[T]` লিখে `int`, `f64` আর `string` মান দিয়ে কল করুন।
2. `push` আর `pop() ?T` সহ জেনেরিক `Queue[T]` লিখুন, আর `none` ফেরত না দেওয়া
   পর্যন্ত খালি করুন।
3. `==` ব্যবহার করে `contains[T](items []T, x T) bool` লিখুন। কোন টাইপগুলো দিয়ে
   এটি কল করা যায়, আর কেন?
