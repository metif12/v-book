# হ্যালো, V!

একটু বেশি আকর্ষণীয় একটি প্রোগ্রাম:

```v
fn main() {
    name := 'V'
    println('Hello, ${name}!')
    println('${name} is a great language.')
}
```
```output
Hello, V!
V is a great language.
```

এটি `hello.v` নামে সেভ করে চালান:

```bash
v run hello.v
```

```text
Hello, V!
V is a great language.
```

## স্ট্রিং ইন্টারপোলেশন

একক উদ্ধৃত স্ট্রিংয়ের ভেতরে `${expr}` এক্সপ্রেশনটি মূল্যায়ন করে তার
ফলাফলকে টেক্সটে রূপান্তর করে:

```v
fn main() {
    a := 42
    b := 3.14
    println('a = ${a}, b = ${b}')
    println('a + 10 = ${a + 10}')
}
```
```output
a = 42, b = 3.14
a + 10 = 52
```

শুধু নাম নয়, যেকোনো এক্সপ্রেশন চলে: পাটিগণিত, ফাংশন কল, ফিল্ড
অ্যাক্সেস।

সাধারণ ভেরিয়েবলের জন্য ব্রেস বাদ দেওয়া যায়:

```v
fn main() {
    name := 'V'
    println('Hello, $name!')
    println('Hello, ${name.to_upper()}!')
}
```
```output
Hello, $name!
Hello, V!
```

`$name` হল `${name}`-এর সংক্ষিপ্ত রূপ; এর চেয়ে জটিল কিছুতে ব্রেস লাগে।

## ইন্টারপোলেশন রূপান্তর করে; `+` করে না

`+`-এর জন্য দুই পাশে একই টাইপ থাকতে হয়, তাই একটি সংখ্যা স্ট্রিংয়ের সাথে
জোড়া দেওয়া যায় না:

```v ignore
fn main() {
    n := 1
    println('n = ' + n) // does not compile: string + int
}
```

এর সমাধান ইন্টারপোলেশন - এটি যেকোনো কিছুকে রূপান্তর করে:

```v
fn main() {
    n := 1
    println('n = ${n}')
}
```
```output
n = 1
```

## ভেরিয়েবল

`:=` একটি ভেরিয়েবল ঘোষণা করে এবং আরম্ভ করে। টাইপ অনুমান করা হয়:

```v
fn main() {
    name := 'V'
    version := 0.5
    is_awesome := true
    println('${name} v${version} is awesome: ${is_awesome}')
}
```
```output
V v0.5 is awesome: true
```

ভেরিয়েবল ডিফল্টভাবে অপরিবর্তনযোগ্য - `mut`-এর জন্য
[ভেরিয়েবল এবং মিউটেবিলিটি](ch03-01-variables.md) দেখুন।

## ইন্টারপোলেশন `str()` কল করে

struct-এর জন্য, `${value}` তার `str()` মেথড থাকলে সেটিই ব্যবহার করে:

```v
struct Point {
    x int
    y int
}

fn (p Point) str() string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := Point{x: 1, y: 2}
    println('point: ${p}')
}
```
```output
point: (1, 2)
```

এইভাবে কাস্টম টাইপগুলো নিজেদের সুন্দরভাবে প্রিন্ট করে - দেখুন
[মেথড](ch05-02-methods.md)।

## পরবর্তী

[হ্যালো, ওয়ার্ল্ড!](ch01-04-by-example-hello-world.md)
