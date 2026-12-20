# Option টাইপ

একটি option এমন মান যা অনুপস্থিত হতে পারে: `?T` হল হয় একটি `T` নয়তো `none`। V-তে `null` নেই, তাই "এখানে কিছু নেই" এমন একটি টাইপ যা কম্পাইলার আপনাকে সামলাতে বাধ্য করে। যে ম্যাপ লুকআপ মিস করে বা যে খোঁজা কিছু খুঁজে পায় না সে option ফেরত দেয়।

## মূল বিষয়

`?T` ফেরত দেওয়া ফাংশন হয় মান নয়তো `none` দেয়:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

`or` ব্লক শুধু ফলাফল `none` হলে চলে, আর তার শেষ এক্সপ্রেশন ফলব্যাক। option সরাসরি প্রিন্ট করলে তার মোড়ক দেখায়: `Option(5)`।

## Option তৈরি

কাস্ট দিয়ে যেকোনো এক্সপ্রেশনকে option বানানো যায়, আর কয়েকটি স্ট্যান্ডার্ড অপারেশন ইতিমধ্যে option ফেরত দেয় - যেমন ম্যাপ লুকআপ:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

struct ফিল্ডও ঐচ্ছিক হতে পারে, এভাবেই config "সেট করা নেই" প্রকাশ করে:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## Unwrap করা

চারটি রূপ বেশিরভাগ কোড ঢেকে দেয়। প্রথমটি ডিফল্ট:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

দ্বিতীয়টি ফাংশন ছাড়ে - `main`-এ `or { return }`, অন্য option ফাংশনে
`or { return none }`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

তৃতীয়টি `if` guard, যা শুধু সফল শাখায় unwrap করে:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

চতুর্থটি `?` দিয়ে `none` কলারের কাছে প্রোপাগেট করে:

```v
fn inner(n int) ?int {
    if n < 0 {
        return none
    }
    return n * 2
}

fn outer(n int) ?int {
    x := inner(n)?
    return x + 1
}

fn main() {
    println(outer(3) or { -1 })
    println(outer(-1) or { -1 })
}
```
```output
7
-1
```

`?` শুধু সেই ফাংশনে অনুমোদিত যা নিজেই option ফেরত দেয়।

## আরও গভীরে

**`or`-কে মানের টাইপ দিতে হবে, নয়তো বের হতে হবে।** `x or { none }` কম্পাইল
এরর: ব্লককে `int` দিতে হবে, `none` নয়। প্রোপাগেট করতে চাইলে লিখুন `or { return none }`।

**Option বুলিয়ান নয়।** `x` যদি `?int` হয় তবে `if x` ব্যর্থ হয় "non-bool
type `?int` used as if condition" দিয়ে। `if x != none`, `if` guard, বা `or` ব্যবহার করুন।

**`if x != none` শুধু শাখার ভিতরে unwrap করে।** বাইরে `x` আবার option:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

প্রথম লাইন `6` প্রিন্ট করে; দ্বিতীয়টি `Option(5)`, কারণ যাচাই ভেরিয়েবলটি বদলায়নি।

**`match`-ও unwrap করে না।** `none` শাখা চলে, কিন্তু `else` শাখা এখনো option পায়:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

এটি `some Option(5)` প্রিন্ট করে। unwrapped মান চাইলে `or` বা `if` guard
পছন্দ করুন।

**Option মান অনুযায়ী তুলনা হয়।** একই টাইপের দুই option-এর মধ্যে `==` আর
`!=` কাজ করে, আর `none`-এর সাথেও:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` আর `!` বিনিময়যোগ্য নয়।** `?` শুধু option প্রোপাগেট করে; result কলে
এটি ডিপ্রিকেটেড ("propagating a Result like an Option is
deprecated, use `r(n)!`")। option কলে `!` কম্পাইল এরর।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `f` যখন `?T` ফেরত দেয় তখন `x := f()` | কম্পাইল এরর: কলে `or` ব্লক বা `?` লাগে | `or { ... }` যোগ করুন বা প্রোপাগেট করুন |
| `x` যখন `?int` তখন `if x` | কম্পাইল এরর: non-bool type | `if x != none` বা `if` guard |
| `or { none }` | কম্পাইল এরর: ব্লককে `T` দিতে হবে | `or { return none }` |
| option ফাংশনে `f()!` | কম্পাইল এরর: `!` Result প্রোপাগেট করে | `f()?` বা `or` |
| result ফাংশনে `r()?` | ডিপ্রিকেশন এরর | `r()!` |
| `if x != none`-এর পর `x`-কে `int` হিসেবে ব্যবহার | এটি এখনো option | শাখার ভিতরেই ব্যবহার রাখুন |
| `match` `else` unwrap করে ভাবা | এটি এখনো option ধরে | `or` বা guard ব্যবহার করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `?T` | একটি `T` বা `none` |
| `none` | অনুপস্থিত মান |
| `?int(x)` | স্পষ্ট option মান |
| `x or { fallback }` | Unwrap, বা ফলব্যাক ব্যবহার |
| `x or { return none }` | Unwrap, বা প্রোপাগেট |
| `x or { panic('message') }` | Unwrap, বা বাতিল |
| `x?` | `none` প্রোপাগেট (কলার `?T` ফেরত দেয়) |
| `if x := f() { } else { }` | সফল শাখায় unwrap |
| `if x != none { }` | যাচাই, শাখার ভিতরে unwrapped |
| `m[key]` | ম্যাপ লুকআপ, আগেই option |
| `x == y`, `x == none` | Option সমতা |

## অনুশীলনী

1. `first_even(items []int) ?int` লিখুন যা প্রথম জোড় সংখ্যা ফেরত দেয়, বা
   `none`। ডিফল্ট দিয়ে এবং `?` প্রোপাগেশন দিয়ে কল করুন।
2. একটি struct-কে ঐচ্ছিক ফিল্ড দিন। `or` দিয়ে পড়ুন, `none` অ্যাসাইন করুন, আবার
   পড়ুন, আর দুটি আউটপুট ব্যাখ্যা করুন।
3. `!int` ফাংশনের ভিতর থেকে `?int` ফাংশন কল করুন। এরর পড়ুন, তারপর এরর ফেরত
   দেওয়া `or` ব্লক দিয়ে ঠিক করুন।

## পরবর্তী

[result টাইপ](ch09-02-result-type.md)
