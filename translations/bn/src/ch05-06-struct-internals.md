# Struct Internals

## প্রিন্টিং আর তুলনা

`println` struct ফিল্ডে ফিল্ডে প্রিন্ট করে, আর একই টাইপের দুটি struct
`==` দিয়ে তুলনা করা যায়:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

`str()` মেথডওয়ালা struct তার মধ্য দিয়ে প্রিন্ট হয় - দেখুন
[মেথড](ch05-02-methods.md)।

## আরও গভীরে

### struct অ্যাসাইনমেন্ট ফিল্ড কপি করে, তাদের পেছনের ডেটা নয়

Struct ভ্যালু টাইপ: `b := a` প্রতিটি ফিল্ড কপি করে। স্কেলার ফিল্ডের জন্য সেটি
পূর্ণ কপি, কিন্তু অ্যারে, ম্যাপ আর স্ট্রিং ফিল্ড ভাগ করা ডেটার দিকে পয়েন্ট করা
হেডার, তাই কপিটি একই বাফারকে alias করে:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` থাকে `1`, কিন্তু `h.items`-ও বদলায়। কপিটি স্বাধীন দরকার হলে অ্যারে
ফিল্ড ক্লোন করুন: `h2.items = h.items.clone()`।

### লেআউট আর attribute

সারিবদ্ধতার জন্য struct ফিল্ডে প্যাডিং দেওয়া হয়, যা সাধারণত চাই, আর মাঝেমধ্যে
এড়ানো দরকার যখন struct C-তে ঢোকে:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` প্যাডিং সরায় (এখানে `8`-এর বদলে `5` বাইট)। বাইনারি ফরম্যাট আর
C ইন্টরপে এটি ব্যবহার করুন, যেখানে লেআউট চুক্তির অংশ।

এক বাইটের ফিল্ড লেখা হয় `u8`: বর্তমান V-তে `byte` কোনো টাইপ নয়, তাই
`b byte` অজানা-টাইপ এরর দেয়।

ফিল্ডের নাম কীওয়ার্ডও হতে পারে, যেমন `type` - ফিল্ডের জায়গায় এটি গৃহীত:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

struct-এ `@[noinit]` তার module-এর বাইরে থেকে প্রতিটি লিটারাল আটকায়, তাই মান
পাওয়ার একমাত্র উপায় একটি factory ফাংশন। লাইব্রেরি এভাবেই নির্মাণের সময় একটি
invariant চাপিয়ে দেয়:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `x int`-এ ঘোষিত ফিল্ডে `p.x = 5` | `` field `x` of struct `Point` is immutable `` | ফিল্ডটি `mut:`-এর নিচে আর ভেরিয়েবলটি `mut` ঘোষণা করুন |
| `@[required]` চিহ্নিত ফিল্ড বাদ দেওয়া | `` field `Request.id` must be initialized `` | লিটারালে সেটি দিন |
| ফিল্ড পুনঃক্রমের পর পজিশনাল লিটারাল | মান ভুল ফিল্ডে পড়ে, বা টাইপ এরর | নামসহ ফিল্ড ব্যবহার করুন |
| struct কপি অ্যারে ডিপ-কপি করবে ভাবা | দুটি কপিই অ্যারে বাফার ভাগ করে | ফিল্ডটি স্পষ্টভাবে ক্লোন করুন |
| কোনো ফিল্ড ছাড়া `@[params]` ফাংশন কল | শুধু `@[params]`-এর সাথে চলে; নয়তো `` expected 1 argument, but got 0 `` | attribute যোগ করুন বা একটি ফিল্ড পাঠান |
| `@[packed]` বিনামূল্যে ভাবা | লেআউট ঠিক ফিল্ডের আকার, কোনো alignment প্যাডিং নেই | শুধু লেআউট-সংবেদনশীল ডেটার জন্য ব্যবহার করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `T{field: value}` | নামসহ লিটারাল |
| `T{value1, value2}` | পজিশনাল লিটারাল, ঘোষণার ক্রমে |
| `T{}` | প্রতিটি ফিল্ড তার ডিফল্ট বা শূন্য মানে |
| `&T{...}` | struct মানের রেফারেন্স; এক্সপ্রেশনের টাইপ `&T` |
| `...other` | `other`-এর প্রতিটি ফিল্ড কপি, তারপর ওভাররাইড |
| `@[required]` | প্রতিটি লিটারালে ফিল্ড দিতে হবে |
| `@[params]` | শেষের struct আর্গুমেন্ট বাদ দেওয়া যায় |
| `@[noinit]` | ঘোষণাকারী module-এর বাইরে কোনো লিটারাল নেই |
| `@[packed]` | ফিল্ডের মাঝে প্যাডিং নেই |
| `struct { ... }` | অ্যানোনিমাস struct টাইপ |

## অনুশীলনী

1. `width` আর `height` দিয়ে একটি আয়তক্ষেত্র মডেল করুন, ডিফল্ট দিন `1`, আর একটি ফিল্ডে ভিন্ন এমন দুটি ইনস্ট্যান্স প্রিন্ট করুন।
2. আপডেট সিনট্যাক্স দিয়ে `fn birthday(u User) User` লিখুন, তারপর পুরনো ও নতুন user প্রিন্ট করুন।
3. একটি ফিল্ড `@[required]` চিহ্নিত করুন, খালি লিটারাল ফেল করে তা নিশ্চিত করুন, তারপর একটি বৈধটি বানান।

## Next

[অধ্যায় 6: enum এবং sum type](ch06-enums-and-sum-types.md)
