# অধ্যায় 6: Enum এবং sum type

"নির্দিষ্ট সেটের একটি জিনিস" ধরার দুই টাইপ। একটি enum হল নামকরা কনস্ট্যান্টের
নির্দিষ্ট সেটের একটি - একটি রঙ, একটি অবস্থা, একটি দিক। একটি sum type হল
*টাইপ*-এর নির্দিষ্ট সেটের একটি - এমন আকৃতি যা হয় বৃত্ত নয়তো আয়তক্ষেত্র, এমন মান
যা হয় int নয়তো string। দুটোই চেকড টাইপ, আর দুটোই `match`-এর সাথে স্বাভাবিকভাবে
জোড়া লাগে, V-এর প্যাটার্ন-ম্যাচিং গঠন।

## Enum

একটি enum ভ্যারিয়েন্টের একটি সেট ঘোষণা করে। প্রতিটি ভ্যারিয়েন্টের একটি
ইন্টিজার মান থাকে, আর কম্পাইলার যাচাই করে enum টাইপের মান তাদের একটি কি না:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

`match` শাখার ভিতরে `.red` হল `Color.red`-এর সংক্ষিপ্ত রূপ। Enum স্পষ্ট মানও
বহন করতে পারে (`ok = 200`), সরু ইন্টিজার ভিত্তি ব্যবহার করতে পারে
(`enum Code as u8`), `@[flag]` দিয়ে বিট ফ্ল্যাগ হিসেবে কাজ করতে পারে, আর
`int`-এর সাথে রূপান্তরিত হতে পারে। সবই আছে [Enum](ch06-01-enums.md)-এ।

## Sum type

একটি sum type বিদ্যমান টাইপের একটি union-এর নাম দেয়:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

`Circle` শাখার ভিতরে কম্পাইলার জানে `s` একটি `Circle`, তাই `s.radius` বৈধ।
সেই সংকুচনই মূল কথা: match প্রতিটি ভ্যারিয়েন্ট সামলায়, আর প্রতিটি শাখা সঠিক
টাইপ দেখে। সম্পূর্ণ কাহিনি, `is` চেক আর `as` কাস্টসহ, আছে
[sum type](ch06-02-sum-types.md)-এ।

## প্যাটার্ন ম্যাচিং

`match` একটি মানকে শাখাগুলোর সাথে তুলনা করে আর প্রথম মিলটি চালায়। এটি
এক্সপ্রেশনও, তাই মান উৎপন্ন করতে পারে:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` একটি option কে তখনই খোলে যখন তার মান থাকে - কয়েকটি প্যাটার্ন
রূপের একটি, আলোচনা আছে [প্যাটার্ন ম্যাচিং](ch06-03-pattern-matching.md)-এ।

## আরও গভীরে: exhaustiveness একরকম নয়

sum type-এর উপর match প্রতিটি ভ্যারিয়েন্ট ঢাকতে হবে, নয়তো কম্পাইলার তা
প্রত্যাখ্যান করে। enum-এর উপর match ঠিক একইভাবে যাচাই হয় *না*: একটি ভ্যারিয়েন্ট
বাদ দেওয়া কম্পাইল হয়, আর না-মেলা মান অনির্ধারিত ফলাফলে গড়িয়ে পড়ে। সবসময়
প্রতিটি enum ভ্যারিয়েন্ট তালিকাভুক্ত করুন, বা `else` যোগ করুন। এই অসামঞ্জস্য
সহজে চোখ এড়ায় আর মনে রাখার মতো; দেখানো আছে
[প্যাটার্ন ম্যাচিং](ch06-03-pattern-matching.md)-এ।

## এই অধ্যায়ে

| পৃষ্ঠা | যা কভার করে |
|---|---|
| [Enum](ch06-01-enums.md) | ভ্যারিয়েন্ট, মান, `from`, ফ্ল্যাগ, অন্তর্নিহিত টাইপ |
| [sum type](ch06-02-sum-types.md) | টাইপের union, `is`, `as`, মেথড, exhaustiveness |
| [প্যাটার্ন ম্যাচিং](ch06-03-pattern-matching.md) | `match` রূপ, রেঞ্জ, option, `match true` দিয়ে guard |
| [struct, enum এবং match](ch06-04-by-example-structs-and-enums.md) | |

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `else` ছাড়া enum-এ `match` আর একটি ভ্যারিয়েন্ট বাদ | কম্পাইল হয়; না-মেলা মান অনির্ধারিত ফলাফল দেয় | প্রতিটি ভ্যারিয়েন্ট ঢাকুন বা `else` যোগ করুন |
| `else` ছাড়া sum type-এ `match` আর একটি ভ্যারিয়েন্ট বাদ | `` match must be exhaustive `` | শাখাটি যোগ করুন, বা `else` |
| `Circle` শাখার বাইরে `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | আগে `match` বা `is` দিয়ে সংকুচিত করুন |
| int থেকে `Color(2)` কাস্ট | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` ব্যবহার করুন |
| option-এর উপর মানের সাথে `match` | `` only checks against none `` | আগে খুলুন: `if v := x { ... }` |

## অনুশীলনী

1. `next()` মেথডসহ একটি enum হিসেবে ট্রাফিক লাইট মডেল করুন, আর তার উপর match করুন।
2. `type Expr = int | string` সংজ্ঞায়িত করুন আর `describe(e Expr) string` লিখুন।
3. একটি enum-এর উপর match লিখুন যা একটি ভ্যারিয়েন্ট বাদ দেয়, তারপর `else` যোগ করুন আর পার্থক্য ব্যাখ্যা করুন।

## পরবর্তী

[অধ্যায় 7: module এবং প্যাকেজ](ch07-modules-and-packages.md)
