# ফাংশন

একটি ফাংশন হল নাম দেওয়া কাজের টুকরো: তাকে একটি নাম দিন, যে মানগুলো লাগে
(প্যারামিটার), আর সে কী ফেরত দেয় (রিটার্ন টাইপ)। V-তে সাধারণ ফাংশন আর
টাইপের উপর মেথড আছে - এই পৃষ্ঠায় সাধারণ ফাংশন; মেথড আছে
[struct](ch05-structs.md)-এ।

## ঘোষণা আর কল

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

সিগনেচারটি বাঁ থেকে ডানে পড়লে: `fn`, নাম, `name type` জোড়া হিসেবে
প্যারামিটার, তারপর রিটার্ন টাইপ। `main` বিশেষ: এটি কোনো প্যারামিটার নেয় না
আর কিছু ফেরত দেয় না।

## প্যারামিটার অপরিবর্তনীয়

প্রতিটি ভেরিয়েবলের মতো, প্যারামিটারও অন্যথায় ঘোষণা না করলে রিড-অনলি:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` শুধু অ্যারে, interface, map, pointer আর struct-এর জন্য অনুমোদিত।
সংখ্যার জন্য বদলে নতুন মান ফেরত দিন:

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

আর্গুমেন্ট struct বা অ্যারে হলে `mut` ফাংশনটিকে কলারের মান বদলাতে দেয় - সেটি
আলোচনা করা আছে [ওনারশিপ এবং মেমোরি](ch04-ownership-and-memory.md)-তে।

## মান ফেরত দেওয়া

একটি ফাংশন কিছুই ফেরত দিতে পারে না, একটি মান, বা কয়েকটি:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` রিটার্ন টাইপের একটি টাপল। কলের জায়গায় সবগুলো খুলে নিতে পারেন,
বা `_` দিয়ে একটি ফেলে দিতে পারেন:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` ফাংশনটি আগেভাগেই থামায়ও দেয়, যা প্রায়ই নেস্টিংয়ের চেয়ে পরিষ্কার:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## ভ্যারিয়াডিক ফাংশন

`...T` লেখা প্যারামিটার `T` টাইপের যেকোনো সংখ্যক আর্গুমেন্ট গ্রহণ করে, যা
অ্যারে হিসেবে বাঁধা হয়:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## ফাংশন হোইস্ট করা হয়

ঘোষণা করা লাইনের আগেও ফাংশন কল করা যায়:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## মান হিসেবে ফাংশন

একটি ফাংশনের টাইপ লেখা হয় `fn (int) int` - বন্ধনীতে প্যারামিটার, তারপর
রিটার্ন টাইপ। তাই ফাংশন অন্য যেকোনো মানের মতোই পাঠানো যায়:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

`fn (...) { ... }` দিয়ে লেখা অ্যানোনিমাস ফাংশন আরও গভীরে আলোচনা করা আছে
[ফাংশনাল ফিচার](ch13-functional-features.md)-এ।

## রিকার্শন

একটি ফাংশন নিজেকে কল করতে পারে; বেস কেস সেটি থামায়:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## যে ফাংশন ফেল করতে পারে

`?T` রিটার্ন টাইপ মানে "একটি মান বা কিছুই না", আর `!T` মানে "একটি মান বা একটি
এরর"। মান ব্যবহারের আগে কলারকে ব্যর্থতাটি সামলাতে হয়:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

এটিই [এরর হ্যান্ডলিং](ch09-error-handling.md)-এর বিষয়।

## আরও গভীরে

- ফাংশনে ডিফল্ট প্যারামিটার মান নেই আর V-তে ওভারলোডিংও নেই: প্রতিটি
  নাম একবারই ঘোষণা হয়।
- ফাংশনের ভেতরে ঘোষিত সবকিছু তার লোকাল; রিটার্ন মান (বা `mut` আর্গুমেন্ট)
  ছাড়া কিছুই বাইরে যায় না।
- `@[inline]` কম্পাইলারকে একটি ছোট ফাংশন inline করতে বলে - হট পাথের জন্য
  একটি ইশারা, আলোচনা আছে [পারফরম্যান্স](ch22-performance-and-benchmarking.md)-এ।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `int` প্যারামিটারে `mut` | কম্পাইল এরর: মিউটেবল আর্গুমেন্ট শুধু অ্যারে, interface, map, pointer, struct বা তাদের alias-এর জন্য অনুমোদিত | নতুন মান ফেরত দিন |
| প্যারামিটার বদলানো | কম্পাইল এরর: এটি অপরিবর্তনীয় | `mut` হিসেবে ঘোষণা করুন (struct/অ্যারে) বা একটি মান ফেরত দিন |
| রিটার্ন টাইপ ভুলে যাওয়া | ফাংশনটি কোনো মান ফেরত দিতে পারে না | প্যারামিটারের পরে `int`, `string`, ... যোগ করুন |
| একই নামে দুটি ফাংশন | কম্পাইল এরর | একটির নাম বদলান |

## অনুশীলনী

1. কোনো বিল্ট-ইন ব্যবহার না করে `max(a int, b int) int` লিখুন।
2. `count_vowels(s string) int` লিখুন, তারপর `'naïve'`-এর জন্য প্রিন্ট করুন।
3. একটি রিকার্সিভ `fib(n int) int` লিখুন আর `fib(10)`-কে একটি ইটারেটিভ সংস্করণের সাথে তুলনা করুন।

## পরবর্তী

[কমেন্ট](ch03-04-comments.md)
