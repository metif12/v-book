# অধ্যায় 5: Struct

একটি struct হল ফিল্ডের নামকরা গোষ্ঠী: আগের টাইপ দিয়ে গড়া একটি নতুন টাইপ। V
এভাবেই একটি point, user, config বা ট্রি নোড মডেল করে, আর প্রোগ্রামের ডেটার
বেশিরভাগই এই আকৃতি নেয়। V-তে class নেই - struct ডেটা ধরে, আর মেথড হল টাইপের
সাথে জুড়ে দেওয়া ফাংশন - তাই এই অধ্যায়ে পুরো অবজেক্ট-কাহিনি: struct সংজ্ঞায়িত
করা, তাদের মেথড দেওয়া, embedding দিয়ে গঠন করা, আর অন্য module কী দেখতে পাবে
তা নিয়ন্ত্রণ করা।

## মূল বিষয়

struct ঘোষণায় ফিল্ড `name type` হিসেবে লেখা হয়, আর struct লিটারাল নাম দিয়ে
সেগুলো পূরণ করে:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 10, y: 20}
    println('(${p.x}, ${p.y})')
    println(p)
}
```
```output
(10, 20)
Point{
    x: 10
    y: 20
}
```

ফিল্ড পড়া হয় ডট দিয়ে। একটি পজিশনাল রূপও আছে, `Point{10, 20}`, যা ঘোষণার
ক্রম অনুসরণ করে - ছোট টাইপে কাজে লাগে, ক্রম বদলালে ঝুঁকিপূর্ণ।

struct ফিল্ড ডিফল্টভাবে অপরিবর্তনীয়, আর struct ধরে রাখা ভেরিয়েবলও তাই।
ফিল্ড বদলাতে দুই জায়গাতেই `mut` লাগে:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

`mut:` একটি অংশ-শিরোনাম: এর নিচের প্রতিটি ফিল্ড `mut` ইনস্ট্যান্সে
মিউটেবল। `pub:`, `pub mut:` আর `pub mut d int`-এর মতো inline রূপ ভিজিবিলিটি
নিয়ন্ত্রণ করে আর আলোচনা আছে [অ্যাক্সেস মডিফায়ার](ch05-04-access-modifiers.md)-এ।

## মেথড

মেথড হল এমন ফাংশন যার প্রথম প্যারামিটার তার receiver:

```v
struct Point {
    x int
    y int
}

fn (p Point) distance_sq() int {
    return p.x * p.x + p.y * p.y
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 3, y: 4}
    println(p.distance_sq())
    println(p)
}
```
```output
25
(3, 4)
```

ভ্যালু receiver একটি কপিতে কাজ করে; `mut` receiver আসলটি বদলাতে পারে।
`str()` বিশেষ: `println` আর স্ট্রিং ইন্টারপোলেশন এটিই কল করে, এজন্যই
`p` ডিফল্ট ফিল্ড-ডাম্পের বদলে `(3, 4)` হিসেবে প্রিন্ট হয়। বিস্তারিত, pointer
receiver সহ, আছে [মেথড](ch05-02-methods.md)-এ।

## এমবেডেড struct

Embedding একটি struct-কে ফিল্ডের নাম ছাড়া আরেকটির ভেতরে রাখে। ভেতরের টাইপের
ফিল্ড আর মেথড বাইরেরটিতে প্রোমোট হয়:

```v
struct Point {
    x int
    y int
}

struct Circle {
    Point
    radius f64
}

fn main() {
    c := Circle{
        Point: Point{x: 0, y: 0}
        radius: 5.0
    }
    println('(${c.x}, ${c.y}) r=${c.radius}')
}
```
```output
(0, 0) r=5.0
```

এটি কম্পোজিশন, উত্তরাধিকার নয়: কোনো virtual dispatch নেই, আর একটি
`Circle` কোনো `Point` নয়। দেখুন [এমবেডেড struct](ch05-03-embedded-structs.md)।

## অ্যাক্সেস মডিফায়ার

ফিল্ড ডিফল্টভাবে নিজের module-এ প্রাইভেট। `pub` একটি ফিল্ডকে অন্য module
থেকে পাঠযোগ্য করে, আর `pub mut` সেটিকে পাঠযোগ্য করে কিন্তু লেখা যায় শুধু
মূল module-এর ভিতরে:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com'
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

সম্পূর্ণ ম্যাট্রিক্স, মেথড ও ঘোষণার ভিজিবিলিটিসহ, আছে
[অ্যাক্সেস মডিফায়ার](ch05-04-access-modifiers.md)-এ।

## আরও গভীরে: struct কপি অগভীর

struct অ্যাসাইন করলে তার ফিল্ড কপি হয়। স্কেলার ফিল্ড পুরোপুরি কপি হয়, কিন্তু
অ্যারে, ম্যাপ আর স্ট্রিং ফিল্ড হল ভাগ করা ডেটার দিকে পয়েন্ট করা হেডার, তাই কপিটি
সেই ডেটা ভাগ করে:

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
}
```
```output
1
[99, 2]
```

`h.inner.n` থাকে `1` (ভেতরের struct কপি হয়েছিল), অথচ `h.items` বদলায়
(অ্যারে বাফার ভাগ করা)। সাধারণ ভেরিয়েবলের মতোই এই ভ্যালু-বনাম-রেফারেন্স
ব্যবধান, বর্ণনা আছে [ভেরিয়েবল এবং মিউটেবিলিটি](ch03-01-variables.md)-তে।

struct ঘোষণা এমন attribute-ও নেয় যা লিটারাল কীভাবে গড়া হয় বা টাইপ কীভাবে
সাজানো হয় তা বদলায়। সবচেয়ে সাধারণগুলো: `@[required]` (প্রতিটি লিটারালে ফিল্ড
দিতে হবে), `@[params]` (শেষের struct আর্গুমেন্ট বাদ দেওয়া যায়), `@[noinit]` (নিজের
module-এর বাইরে টাইপটি গড়া যায় না) আর `@[packed]` (ফিল্ডের মাঝে প্যাডিং নেই,
C ইন্টরপের জন্য)। প্রতিটির প্রদর্শন আছে
[struct সংজ্ঞায়িত করা](ch05-01-defining-structs.md)-তে।

## এই অধ্যায়ে

| পৃষ্ঠা | যা কভার করে |
|---|---|
| [struct সংজ্ঞায়িত করা](ch05-01-defining-structs.md) | ঘোষণা, লিটারাল, ডিফল্ট, আপডেট সিনট্যাক্স, attribute |
| [মেথড](ch05-02-methods.md) | Receiver, `str()`, pointer receiver, চেইনিং |
| [এমবেডেড struct](ch05-03-embedded-structs.md) | ফিল্ড ও মেথড প্রোমোশন, নামের সংঘাত |
| [অ্যাক্সেস মডিফায়ার](ch05-04-access-modifiers.md) | `pub`, `mut`, `pub mut`, module সীমানা |
| [Struct Internals](ch05-06-struct-internals.md) | |

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `x int`-এ ঘোষিত ফিল্ডে `p.x = 5` | `` field `x` of struct `Point` is immutable `` | ফিল্ডটি `mut:`-এর নিচে আর ভেরিয়েবলটি `mut` ঘোষণা করুন |
| non-`mut` ভেরিয়েবল দিয়ে ফিল্ড বদলানো | ভেরিয়েবলটি অপরিবর্তনীয় | লিখুন `mut p := ...` |
| struct কপি অ্যারে ডিপ-কপি করবে ভাবা | দুটি কপিই অ্যারে বাফার ভাগ করে | ফিল্ডটি ক্লোন করুন: `h2.items = h.items.clone()` |
| embedding-কে উত্তরাধিকার ভাবা | যেখানে `Point` প্রত্যাশিত সেখানে `Circle` গৃহীত হয় না | `c.Point` পাঠান, বা interface ব্যবহার করুন |
| ফিল্ড পুনঃক্রমের পর পজিশনাল লিটারাল | মান ভুল ফিল্ডে পড়ে, বা টাইপ এরর | নামসহ ফিল্ড ব্যবহার করুন: `Point{x: 1, y: 2}` |

## অনুশীলনী

1. `title`, `author` আর `tags []string` ফিল্ডসহ একটি `Book` মডেল করুন, তারপর `str()` মেথড দিয়ে প্রিন্ট করুন।
2. `Counter` struct-কে `mut` receiver সহ একটি `increment()` মেথড দিন আর তিনবার কল করুন।
3. `Note`-এ একটি `Timestamp` struct এমবেড করুন, তারপর `Note` হয়ে প্রোমোট করা মেথডটি কল করুন।

## পরবর্তী

[অধ্যায় 6: enum এবং sum type](ch06-enums-and-sum-types.md)
