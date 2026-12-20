# Enum

একটি enum হল নির্দিষ্ট নামকরা মানের সেটওয়ালা টাইপ। এটি কনস্ট্যান্টের একটি
সেটকে কম্পাইলারের যাচাইযোগ্য টাইপে পরিণত করে, ফলে যে ফাংশন `Color` নেয়
তাকে weekday দেওয়া যায় না। প্রতিটি ভ্যারিয়েন্টের ভেতরে একটি ইন্টিজার মান
থাকে, যা enum-কে সস্তা, hashable আর সহজে রূপান্তরযোগ্য করে।

## enum ঘোষণা করা

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

`match` শাখার ভিতরে `.up` মানে `Direction.up` - মেলানো মান থেকেই টাইপটি
ইতিমধ্যে জানা। লক্ষ্য টাইপ জানা থাকলে অ্যাসাইনমেন্টেও সংক্ষিপ্ত রূপটি কাজ
করে (`steps = .left`)।

## মান আর রূপান্তর

ডিফল্টভাবে প্রথম ভ্যারিয়েন্ট `0` আর পরের প্রতিটি এক বেশি, তাই enum
`int`-এ রূপান্তরিত হয়:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

স্পষ্ট মানের পরে সংখ্যায়ন সেখান থেকেই চলতে থাকে:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` হল `0` (`-1`-এর এক পরে) আর `d` হল `11` (`10`-এর এক পরে)।

`E.from(n)` উল্টো পথে যায় আর একটি result ফেরত দেয়, কারণ প্রতিটি ইন্টিজার
ভ্যারিয়েন্ট নয়:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

পরিসীমার বাইরের সংখ্যার জন্য `from` `invalid value` দিয়ে ফেল করে।

## `str()` আর কাস্টম নাম

`str()` ভ্যারিয়েন্টের আইডেন্টিফায়ার স্ট্রিং হিসেবে ফেরত দেয়, আর `println`
সেটিই ব্যবহার করে:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

নিজের `str()` মেথড সংজ্ঞায়িত করলে সেই ডিফল্টটি প্রতিস্থাপিত হয়:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## অন্তর্নিহিত ইন্টিজার টাইপ

ডিফল্টভাবে অন্তর্নিহিত টাইপ `int`। `as` দিয়ে সরুটি বেছে নেওয়া যায়, যা
মানের আকার ছোট করে:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## Flag enum

`@[flag]` ভ্যারিয়েন্টগুলোকে বিট ফ্ল্যাগ বানায় - মান `1`, `2`, `4`, ... - ফলে
সেগুলো `|` দিয়ে জোড়া লাগে আর `&` বা `.has()` দিয়ে পরীক্ষা হয়:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

একটি ইন্টিজার হিসেবে ভ্রমণ করা option সেটের জন্য ফ্ল্যাগ আদর্শ।

## ম্যাপ কী হিসেবে enum

Enum hashable, তাই ম্যাপ কী হিসেবে ভালো কাজ করে - অবস্থার টেবিল, বা
প্রতি option-এর লেবেল:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## আরও গভীরে

### মান অনন্য হতে হবে

একই মানের দুটি ভ্যারিয়েন্ট কম্পাইল এরর:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

ডুপ্লিকেট ইচ্ছাকৃত হলে - যেমন একই অবস্থার alias - কম্পাইলার
`@[_allow_multiple_values]` প্রস্তাব করে, কিন্তু এটি সংযতভাবে ব্যবহার করুন,
কারণ `str()` আর `from()` ডুপ্লিকেটগুলোর শুধু একটির নাম দিতে পারে।

### শুধু সমতা সংজ্ঞায়িত

`==` আর `!=` enum-এ কাজ করে; ক্রম করে না:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

তুলনা বা পাটিগণিত দরকার হলে `int()` দিয়ে রূপান্তর করুন।

### ইন্টিজারকে enum-এ কাস্ট করা অনিরাপদ

`E.from(n)` চেক করা; কাঁচা কাস্ট নয়, আর V তা বলতে বাধ্য করে:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### Enum match exhaustiveness-এর জন্য যাচাই হয় না

sum type-এর উপর match-এর বিপরীতে enum-এর উপর match-কে প্রতিটি ভ্যারিয়েন্ট
ঢাকতে হয় না। মান কোনো শাখায় না পড়লে ফলাফল অনির্ধারিত - প্রায়ই শূন্য মান,
মাঝেমধ্যে আরও খারাপ। সবসময় প্রতিটি ভ্যারিয়েন্ট ঢাকুন, বা `else` যোগ করুন।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| একই মানের দুটি ভ্যারিয়েন্ট | `` enum value `1` already exists `` | প্রতিটিকে অনন্য মান দিন, বা `@[_allow_multiple_values]` দিয়ে সম্মতি দিন |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)` তুলনা করুন |
| `unsafe` ছাড়া `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` ব্যবহার করুন |
| enum-এ অ-সম্পূর্ণ `match` | কম্পাইল হয়; না-মেলা মান অনির্ধারিত ফলাফল দেয় | প্রতিটি ভ্যারিয়েন্ট তালিকাভুক্ত করুন বা `else` যোগ করুন |
| `str()` কাস্টম লেবেল ফেরত দেবে ভাবা | ওভাররাইড না করলে এটি আইডেন্টিফায়ার ফেরত দেয় | `fn (e E) str() string` সংজ্ঞায়িত করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `enum E { a b c }` | `0`, `1`, `2` মানের ভ্যারিয়েন্ট |
| `enum E { a = 10 b }` | স্পষ্ট আর চলমান মান |
| `enum E as u8` | সরু অন্তর্নিহিত ইন্টিজার টাইপ |
| `@[flag] enum E` | বিট ফ্ল্যাগ: `1`, `2`, `4`, ... |
| `E.a` / `.a` | যোগ্যতাসহ / সংক্ষিপ্ত ভ্যারিয়েন্ট |
| `int(e)` | অন্তর্নিহিত ইন্টিজার |
| `e.str()` | ভ্যারিয়েন্টের নাম, বা আপনার ওভাররাইড |
| `E.from(n)` | ইন্টিজার থেকে `!E` |
| `unsafe { E(n) }` | ইন্টিজার থেকে অনির্ধারিত কাস্ট |

## অনুশীলনী

1. `next()` মেথডসহ ট্রাফিক লাইট একটি enum হিসেবে মডেল করুন যা red, green, yellow ঘোরে।
2. সপ্তাহের দিনের জন্য একটি enum লিখুন `is_weekend() bool` মেথডসহ।
3. পারমিশনের `@[flag]` enum-কে `read`, `write`, `exec` মান দিন; দুটি জোড়া লাগিয়ে প্রতিটি `has()` দিয়ে পরীক্ষা করুন।

## পরবর্তী

[sum type](ch06-02-sum-types.md)
