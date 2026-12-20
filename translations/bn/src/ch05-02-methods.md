# মেথড

মেথড হল receiver সহ ফাংশন: যে মানের উপর এটি কল হয়। receiver নামের আগে
বন্ধনীতে লেখা হয়:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.str())
    println(p)
    println('p = ${p}')
}
```
```output
(10, 20)
(10, 20)
p = (10, 20)
```

`str()` বিশেষ: কোনো টাইপ এটি সংজ্ঞায়িত করলে `println` আর স্ট্রিং ইন্টারপোলেশন
এটিই কল করে, এজন্যই struct-টি কাঁচা ফিল্ডের বদলে `(10, 20)` হিসেবে প্রিন্ট হয়।

## ভ্যালু receiver কপিতে কাজ করে

`mut` ছাড়া receiver মানের একটি কপি। মেথড এটি পড়তে পারে, আর এটি বদলালে শুধু
কপিটি বদলাত:

```v
struct Counter {
mut:
    n int
}

fn (c Counter) peek() int {
    return c.n
}

fn (mut c Counter) inc() {
    c.n++
}

fn main() {
    mut c := Counter{n: 1}
    c.inc()
    println(c.peek())
    println(c.n)
}
```
```output
2
2
```

`inc`-এর `mut` receiver: এটি আসলটি বদলায়, আর কলের জায়গায় ভেরিয়েবলটি
`mut` ঘোষিত হতে হবে। `peek` কিছুই বদলাতে পারে না।

## Pointer receiver

receiver হিসেবে `&T` মানের বদলে ঠিকানা পাঠায় - বড় struct শুধু পড়তে চাইলে
কাজে লাগে:

```v
struct Point {
    x int
    y int
}

fn (p &Point) shifted(dx int) Point {
    return Point{x: p.x + dx, y: p.y}
}

fn main() {
    p := Point{x: 10, y: 20}
    println(p.shifted(5))
}
```
```output
Point{
    x: 15
    y: 20
}
```

## Alias-এর উপর মেথড

টাইপ alias-ও মেথড পেতে পারে, এভাবেই primitive-এ আচরণ যোগ করা হয়:

```v
type Celsius = f64

fn (c Celsius) fahrenheit() f64 {
    return f64(c) * 9.0 / 5.0 + 32.0
}

fn main() {
    println(Celsius(100).fahrenheit())
}
```
```output
212.0
```

কাস্ট `f64(c)` দরকার: alias একটি আলাদা টাইপ, আর V স্পষ্টভাবে রূপান্তর করে।

## চেইনিং

যে মেথড মান ফেরত দেয় তাকে চেইন করা যায়:

```v
struct Vec {
    x int
    y int
}

fn (v Vec) add(o Vec) Vec {
    return Vec{x: v.x + o.x, y: v.y + o.y}
}

fn main() {
    a := Vec{x: 1, y: 2}
    b := Vec{x: 3, y: 4}
    println(a.add(b).add(a))
}
```
```output
Vec{
    x: 5
    y: 8
}
```

## আরও গভীরে

- মেথড টাইপের namespace-এ থাকে: `Point.str` আর `Vec.str` সংঘাত করে না, কিন্তু
  একই টাইপে ভিন্ন প্যারামিটার টাইপ দিয়ে একই নাম ওভারলোড করা যায় না।
- `mut` receiver রেফারেন্স দিয়ে পাঠানো হয় - `mut` ফাংশন আর্গুমেন্টের মতোই
  নিয়ম ([ফাংশন](ch03-03-functions.md))।
- Interface মেথড সেট মেথড দিয়েই গড়া, তাই সঠিক মেথড থাকলে একটি টাইপ interface
  "ইমপ্লিমেন্ট" করে (দেখুন
  [অ্যাডভান্সড ফিচার](ch12-advanced-features.md))।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| non-`mut` মানে `mut` মেথড কল | কম্পাইল এরর | ভেরিয়েবলটি `mut` ঘোষণা করুন |
| ভ্যালু receiver মিউটেট করবে ভাবা | কপি বদলায় | `mut` receiver ব্যবহার করুন |
| receiver ছাড়া `fn str() string` | এটি সাধারণ ফাংশন, মেথড নয় | যোগ করুন `(p Point)` |
| receiver টাইপ ভুলে যাওয়া | কম্পাইল এরর | receiver স্পষ্টভাবে লিখুন |

## অনুশীলনী

1. `Rectangle` struct-কে `area()` আর `scale(factor int)` মেথড দিন।
2. `Money` struct-এ `str()` সংজ্ঞায়িত করুন যাতে এটি `12.50 USD` হিসেবে প্রিন্ট হয়।
3. একটি `Celsius` alias যোগ করুন আর `fahrenheit()` ও `kelvin()` দুই মেথডই।

## পরবর্তী

[এমবেডেড struct](ch05-03-embedded-structs.md)
