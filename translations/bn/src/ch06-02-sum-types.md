# Sum type

একটি sum type এমন টাইপ যা অন্য টাইপের নির্দিষ্ট সেটের ঠিক একটি ধরে। "এই মানটি
হয় একটি বৃত্ত নয়তো একটি আয়তক্ষেত্র" - interface বা untyped blob-এর আশ্রয় না
নিয়ে V-এর উত্তর এটিই: কম্পাইলার প্রতিটি সম্ভাব্য ভ্যারিয়েন্ট জানে, আর একটি
`match` সঠিক ফিল্ডসহ প্রতিটির যত্ন নিতে পারে।

## মূল বিষয়

`type Name = A | B | C` দিয়ে sum type ঘোষণা করুন:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

`Shape` প্রত্যাশিত জায়গায় `Circle` পাঠালে অন্তর্নিহিতভাবে রূপান্তরিত হয়।
`Circle` শাখার ভিতরে কম্পাইলার `s`-কে `Circle`-এ সংকুচিত করে, তাই `s.radius`
বৈধ। রূপান্তর স্পষ্টভাবেও হতে পারে: `Shape(c)`।

## `is` আর `as`

`is` ভ্যারিয়েন্ট পরীক্ষা করে, আর `if`-এর ভিতরে টাইপটি সংকুচিত করে:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` sum মানকে ভ্যারিয়েন্টে রূপান্তর করে যখন আপনি আগেই জানেন এটি কোনটি:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

ভুল ভ্যারিয়েন্টে `as` কাস্ট কম্পাইল এরর নয়, রানটাইম প্যানিক। প্যানিকটি পড়ে
`as cast: cannot cast main.Rectangle to main.Circle`। `match` বা `is` চেক
বেছে নিন।

## এক শাখায় কয়েকটি ভ্যারিয়েন্ট

একইভাবে সামলানো হলে একটি শাখা একাধিক টাইপ তালিকাভুক্ত করতে পারে:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

শাখাটি একক ভ্যারিয়েন্টে সংকুচিত হয় না, তাই এর ভিতরে ভ্যারিয়েন্ট-নির্দিষ্ট
ফিল্ড পড়া যায় না।

## sum type-এর উপর মেথড

মেথড অন্য যেকোনো টাইপের মতোই sum type-এ যুক্ত হয়, আর প্রতিটি `self`-এর উপর
match করে:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## ভ্যারিয়েন্ট হিসেবে primitive আর অ্যারে

ভ্যারিয়েন্টকে struct হতে হয় না - যেকোনো টাইপ চলে, primitive, অ্যারে আর
রেফারেন্সসহ:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## আরও গভীরে

### Match অবশ্যই সম্পূর্ণ হতে হবে

প্রতিটি sum-type ভ্যারিয়েন্ট `match`-এ থাকতে হবে, নয়তো কম্পাইলার তা
প্রত্যাখ্যান করে:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

সব ভ্যারিয়েন্ট ঢাকা পড়লে `else` যোগ করাই তখন এরর: কম্পাইলার বলে match
সম্পূর্ণ আর `else` অপ্রয়োজনীয়। কোনো ভ্যারিয়েন্ট সত্যিই অসম্পূর্ণ থাকা
অবস্থায় তবেই `else` ব্যবহার করুন।

### সমতা আর প্রিন্টিং

sum মান `==` আর `!=` দিয়ে তুলনীয় যখন তাদের payload তুলনীয়, আর ভ্যারিয়েন্টকে
মোড়ানো sum type হিসেবে প্রিন্ট হয়:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### এক-টাইপের `type` ঘোষণা একটি আলাদা টাইপ

`type One = Circle` alias নয়: এটি নতুন নামকরা টাইপ যার একমাত্র ভ্যারিয়েন্ট
`Circle`, আর এটি `One(Circle{...})` হিসেবে প্রিন্ট হয়।

### sum type রেফারেন্স ধরে রাখতে পারে

একটি ভ্যারিয়েন্ট রেফারেন্স হতে পারে, যা রিকার্সিভ গঠনকে তার সন্তান কপি করা
থেকে বাঁচায়:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `match`-এ একটি ভ্যারিয়েন্ট বাদ | `` match must be exhaustive `` | শাখাটি বা `else` যোগ করুন |
| সব ভ্যারিয়েন্ট ঢাকা থাকা অবস্থায় `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` সরান |
| সংকুচন ছাড়া `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | `Circle` শাখা বা `if s is Circle` ব্যবহার করুন |
| `Rectangle`-এ `s as Circle` | রানটাইম প্যানিক: `as cast: cannot cast ...` | আগে `is` দিয়ে যাচাই করুন, বা `match` ব্যবহার করুন |
| ভ্যারিয়েন্ট হিসেবে `none` যোগ | `` named sum type cannot have none as its variant `` | ঐচ্ছিক sum type-এর জন্য `?Shape` ব্যবহার করুন |
| interface-এর dynamic dispatch প্রত্যাশা | sum type কংক্রিট টাইপের বদ্ধ সেট | খোলা পলিমরফিজমের জন্য interface ব্যবহার করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `type S = A ...` | sum type ঘোষণা; ভ্যারিয়েন্ট `|` দিয়ে আলাদা |
| `S(a)` | ভ্যারিয়েন্টকে sum type-এ রূপান্তর |
| `match s { A { ... } B { ... } }` | প্রতিটি ভ্যারিয়েন্ট সামলায়, সংকুচিত |
| `s is A` | ভ্যারিয়েন্ট পরীক্ষা; `if`-এর ভিতরে সংকুচিত করে |
| `s as A` | ভ্যারিয়েন্টে রূপান্তর; ভুল হলে প্যানিক |

## অনুশীলনী

1. `type Expr = int | string` সংজ্ঞায়িত করুন, তারপর `match` দিয়ে `describe(e Expr) string` লিখুন।
2. `Shape`-এ একটি `Square` ভ্যারিয়েন্ট আর `perimeter()` মেথড যোগ করুন যা প্রতিটি ভ্যারিয়েন্ট সামলায়।
3. একবার ভুল ভ্যারিয়েন্টে `as` কল করুন, প্যানিক পড়ুন, তারপর `is` দিয়ে আবার লিখুন।

## পরবর্তী

[প্যাটার্ন ম্যাচিং](ch06-03-pattern-matching.md)
