# প্যাটার্ন ম্যাচিং

`match` হল V-এর বহুমুখী শাখা। এটি একটি মানকে প্যাটার্নের তালিকার সাথে তুলনা
করে, প্রথম মিলে যাওয়া শাখাটি চালায়, আর - অনেক ভাষার `switch`-এর বিপরীতে -
এটি একটি এক্সপ্রেশন, তাই পুরো গঠনটিই মান উৎপন্ন করতে পারে। এটি সংখ্যা, স্ট্রিং,
rune, enum, option আর sum type-এ কাজ করে, যা এটিকে
[অধ্যায় 6](ch06-enums-and-sum-types.md)-এর স্বাভাবিক সঙ্গী করে তোলে।

## মূল বিষয়

প্রতিটি শাখা একটি প্যাটার্ন তারপর একটি ব্লক। কোনো প্যাটার্ন না মিললে `else`
তা ধরে:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

কমা দিয়ে এক শাখার জন্য কয়েকটি মান তালিকাভুক্ত হয়, আর `a...b` একটি
অন্তর্ভুক্তিমূলক রেঞ্জ: `3...5` মেলে `3`, `4` আর `5`-এর সাথে। `else` শাখা সেই
মানগুলো ধরে যা প্যাটার্নগুলো ঢাকে না - এটি ছাড়া না-মেলা `int` নিঃশব্দে শূন্য
মান উৎপন্ন করে।

একই রূপ স্ট্রিং-এ কাজ করে, আর মেলা শাখার শেষ এক্সপ্রেশনই পুরো `match`-এর
মান:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## শর্তের উপর ম্যাচিং

`true`-এর উপর ম্যাচ করলে `match` হয়ে যায় `if - else if - else` চেইন:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

guarded শাখা লেখার এটিই idiomatic উপায় - প্রতি শাখায় একটি শর্ত, অগ্রাধিকার
ক্রমে।

## Enum

enum-এর জন্য `.variant` হল `Enum.variant`-এর সংক্ষিপ্ত রূপ, আর শাখাগুলো
স্টেট মেশিনের মতো পড়া যায়:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## Sum type

sum type-এ match করলে ভ্যারিয়েন্ট টাইপগুলোর নাম দিতে হয়। শাখার ভিতরে মানটি
সেই টাইপে সংকুচিত হয়:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

এখানে `else` নেই, আর কম্পাইলার নিশ্চিত করে প্রতিটি ভ্যারিয়েন্ট ঢাকা পড়েছে:
শাখা বাদ পড়লে এরর, আর অপ্রয়োজনীয় `else`-ও এরর।

## Option

ঐচ্ছিক মান `none`-এর উপর মেলে; বাকি সব `else`-এ যায়:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

`else` শাখার ভিতরে `o` এখনো `?int` - মান ব্যবহার করতে `if v := o { ... }` বা
`or` দিয়ে খুলুন।

## আরও গভীরে

### রেঞ্জ অন্তর্ভুক্তিমূলক আর তিনটি ডট ব্যবহার করে

`1...5` মেলে `1` থেকে `5` পর্যন্ত। বাদমূলক রূপ `1..5` প্রত্যাখ্যাত:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

রেঞ্জ `int` আর `rune`-এ কাজ করে (এবং সেগুলোর কনস্ট্যান্টে):

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### Enum match যাচাই হয় না, sum-type match হয়

enum-এর উপর `match` একটি ভ্যারিয়েন্ট বাদ থাকলেও কম্পাইল হয়। সেই ভ্যারিয়েন্ট
রানটাইমে দেখা দিলে এক্সপ্রেশন অনির্ধারিত ফলাফল দেয় - এক রানে খালি স্ট্রিং,
আরেক রানে ক্র্যাশ। সবসময় প্রতিটি ভ্যারিয়েন্ট তালিকাভুক্ত করুন বা `else`
যোগ করুন।

sum type-এর উপর `match` কম্পাইল টাইমে যাচাই হয়, তাই enum-এর সেই সাবধানী
অভ্যাস সেখানে অপ্রয়োজনীয় - আর সব ঢাকা পড়লে `else` নিষিদ্ধ।

### অ্যারে বিষয়বস্তু দিয়ে মেলে

একটি প্যাটার্ন অ্যারে হতে পারে, আর এটি এলিমেন্টে এলিমেন্টে তুলনা করে:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### যা প্যাটার্ন হতে পারে না

- Struct লিটারাল: `Point{x: 1, y: 2}` match শাখায় সিনট্যাক্স এরর।
  বদলে একটি ফিল্ড ম্যাচ করুন, বা `if` ব্যবহার করুন।
- option-এর ভিতরের মান: `match o { 5 { ... } }` প্রত্যাখ্যাত হয়
  `` match expression with Option type only checks against `none` `` বার্তাসহ। আগে
  unwrap করুন।
- result-এর `ok` / `err` শাখা: V-তে এমন প্যাটার্ন নেই। `!T` সামলান
  `or { ... }` বা `!` দিয়ে।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| শাখায় `1..5` | `` match only supports inclusive (`...`) ranges `` | লিখুন `1...5` |
| `else` ছাড়া enum ভ্যারিয়েন্ট বাদ | কম্পাইল হয়; রানটাইমে অনির্ধারিত ফলাফল | প্রতিটি ভ্যারিয়েন্ট ঢাকুন বা `else` যোগ করুন |
| sum-type ভ্যারিয়েন্ট বাদ | `` match must be exhaustive `` | শাখাটি যোগ করুন |
| সম্পূর্ণ sum-type match-এ `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` সরান |
| option-কে মানের সাথে মেলা | `` only checks against `none` `` | `if v := o` দিয়ে খুলুন |
| match-এ `ok` / `err` | `` undefined ident: `ok` `` | `or { ... }` বা `!` ব্যবহার করুন |
| প্যাটার্ন হিসেবে `Point{x: 1}` | `` invalid expression: unexpected token `{` `` | `p.x` ম্যাচ করুন, বা `if` ব্যবহার করুন |

## রেফারেন্স

| প্যাটার্ন | যা মেলে |
|---|---|
| `5` | একটি নির্দিষ্ট মান |
| `1, 2` | কয়েকটি মানের যেকোনোটি |
| `1...5` | একটি অন্তর্ভুক্তিমূলক রেঞ্জ |
| `'text'` | একটি স্ট্রিং |
| `.variant` | একটি enum ভ্যারিয়েন্ট |
| `Type { ... }` | একটি sum-type ভ্যারিয়েন্ট, সংকুচিত |
| `none` | একটি খালি option |
| `else` | উপরের কোনোটিতে না-মেলা যেকোনো কিছু |
| `match true { cond { ... } }` | বুলিয়ান শর্ত |

## অনুশীলনী

1. রেঞ্জ ব্যবহার করে `fn season(month int) string` লিখুন, অবৈধ মাসের জন্য `else` সহ।
2. একটি `?string` ম্যাচ করুন: খালি ক্ষেত্রে `none` প্রিন্ট করুন আর নয়তো মানটি খুলুন।
3. `Shape`-এ একটি `Square` ভ্যারিয়েন্ট যোগ করুন আর `area` এবং `else`-হীন নতুন একটি `match` - দুই জায়গাতেই সামলান।

## পরবর্তী

[struct, enum এবং match](ch06-04-by-example-structs-and-enums.md)
