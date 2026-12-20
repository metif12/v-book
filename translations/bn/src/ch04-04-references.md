# রেফারেন্স

একটি রেফারেন্স - লেখা হয় `&T` - হল এমন একটি মান যা অন্য মানের দিকে পয়েন্ট
করে। এর দুইটি দৈনন্দিন ব্যবহার: বড় ডেটা কপি এড়ানো, আর ফাংশনকে কলারের মান
বদলাতে দেওয়া।

## ঠিকানা আর ডিরেফারেন্সিং

`&x` হল `x`-এর ঠিকানা; `*p` ঠিকানা `p`-তে থাকা মান পড়ে:

```v
struct Point {
    x int
    y int
}

fn main() {
    x := 42
    p := &x
    println(*p)      // * reads through the pointer
    pt := Point{x: 1, y: 2}
    q := &pt
    println(q.x)     // fields are dereferenced automatically
    println((*q).y)  // the explicit form
}
```
```output
42
1
2
```

`p` হল `&int` আর `q` হল `&Point`। টাইপই বলে দেয় ওপাশে কী আছে।

## প্যারামিটার হিসেবে রেফারেন্স

pointer প্যারামিটার বড় struct কপি করা এড়ায়। এর পিছনের মান বদলাতে হলে
প্যারামিটার আর আর্গুমেন্ট দুটোকেই `mut` চিহ্নিত করতে হবে:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c &Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut &c)
    println(c.n)
}
```
```output
1
```

স্বাভাবিক রূপটি একই ধারণা, শুধু কলের জায়গায় `&` লিখতে হয় না: `mut`
struct প্যারামিটার যেভাবেই হোক রেফারেন্স দিয়ে পাঠানো হয়:

```v
struct Counter {
mut:
    n int
}

fn bump(mut c Counter) {
    c.n++
}

fn main() {
    mut c := Counter{}
    bump(mut c)
    println(c.n)
}
```
```output
1
```

`mut` শুধু অ্যারে, interface, map, pointer, struct আর তাদের alias-এর জন্য
অনুমোদিত। সংখ্যা মিউটেবলভাবে পাঠানো যায় না - নতুন মান ফেরত দিন:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

## অ্যারে আগেই রেফারেন্সের মতো

অ্যারে ভেরিয়েবল তার বাফারের দিকে পয়েন্ট করা একটি হেডার ধরে, তাই `mut` অ্যারে
প্যারামিটারওয়ালা ফাংশন কলারের এলিমেন্ট বদলায়:

```v
fn modify(mut arr []int) {
    arr << 42
}

fn main() {
    mut data := [1, 2, 3]
    modify(mut data)
    println(data)
}
```
```output
[1, 2, 3, 42]
```

## pointer receiver সহ মেথড

মেথড হল receiver সহ ফাংশন; receiver-এ `mut` একইভাবে কাজ করে
([struct](ch05-structs.md) দেখুন):

```v
struct Counter {
mut:
    n int
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{}
    c.inc()
    println(c.n)
}
```
```output
1
```

## লাইফটাইম: রেফারেন্স তার মানের চেয়ে বেশি বাঁচতে পারবে না

রেফারেন্স শুধু ততক্ষণ বৈধ যতক্ষণ যে মানে পয়েন্ট করছে সেটি বেঁচে আছে। লোকাল
ভেরিয়েবলের ঠিকানা ফেরত দেওয়া একটি বাগ - কলার পড়ার সময় ফ্রেম আর থাকে না:

```v ignore
fn bad() &int {
    x := 42
    return &x // the frame dies: this address is stale
}
```

V-তে Rust-ধাঁচের lifetime অ্যানোটেশন নেই; যা কম্পাইল টাইমে যাচাই করা যায় V
তা করে, বাকিটা আপনার দায়িত্ব।

## আরও গভীরে

- লোকালের ঠিকানা একটি স্ট্যাক ঠিকানা। `&x` নিরাপদ কোডে অনুমোদিত, কিন্তু
  ভেরিয়েবলের আয়ুর বাইরে সেটি রাখা নিরাপদ নয়।
- Pointer পাটিগণিত (`p + 1`) শুধু `unsafe`-এর ভিতরে পাওয়া যায় - দেখুন
  [অধ্যায় 12: অ্যাডভান্সড ফিচার](ch12-advanced-features.md)।
- C ইন্টরপ সীমানা পেরিয়ে raw pointer (`voidptr`) পাঠায়; সেগুলো বাঁচিয়ে রাখার
  নিয়ম আছে [C ইন্টরপ](ch15-c-interop.md)-এ।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `fn f(mut x int)` | কম্পাইল এরর: মিউটেবল আর্গুমেন্ট শুধু অ্যারে, interface, map, pointer, struct বা তাদের alias-এর জন্য অনুমোদিত | নতুন মান ফেরত দিন |
| `fn bump(mut c Counter)`-এর জন্য `bump(c)` | কম্পাইল এরর: আর্গুমেন্টটি মিউটেবল নয় | `bump(mut c)` কল করুন |
| পুরনো pointer দিয়ে পড়া | অনির্ধারিত আচরণ | মালিককে বাঁচিয়ে রাখুন |
| `&` কপি করবে ভাবা | এটি পয়েন্ট করে; ক্লোন করে না | কপির জন্য `.clone()` ব্যবহার করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `&x` | `x`-এর ঠিকানা |
| `p := &T{}` | নতুন struct মানের pointer |
| `*p` | `p` যে মানে পয়েন্ট করে সেটি |
| `p.field` | pointer হয়ে ফিল্ড অ্যাক্সেস (অটো-ডিরেফারেন্স) |
| `fn f(x &T)` | pointer হয়ে পড়া |
| `fn f(mut x &T)` + `f(mut &x)` | pointer হয়ে বদলানো |
| `fn f(mut x T)` + `f(mut x)` | struct আর্গুমেন্ট বদলানোর স্বাভাবিক উপায় |

## অনুশীলনী

1. `fn swap(mut a int, mut b int)` লিখুন - তারপর ব্যাখ্যা করুন কেন এটি কম্পাইল হয় না, আর বদলে `swap(a int, b int) (int, int)` লিখুন।
2. `inc()` আর `reset()` মেথডসহ একটি `Counter` struct বানিয়ে দুটোই কল করুন।
3. `&Point`-এর জন্য `println(*q)` কী প্রিন্ট করবে অনুমান করুন - তারপর যাচাই করুন।

## পরবর্তী

[Memory Internals](ch04-05-memory-internals.md)
