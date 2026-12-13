# এমবেডেড struct

Embedding একটি struct-কে ফিল্ডের নাম ছাড়া আরেকটির ভেতরে রাখে। ভেতরের
struct-এর ফিল্ড আর মেথড বাইরেরটিতে প্রোমোট হয়, এভাবেই V উত্তরাধিকার ছাড়া
"has a" সম্পর্ক প্রকাশ করে: একটি `Circle`-এর একটি `Point` আর একটি radius আছে,
আর সে point-এর ফিল্ড সরাসরি ব্যবহার করতে পারে।

## একটি মান এমবেড করা

বাইরের struct-এর ভেতরে একা টাইপের নামটি একটি লাইনে লিখুন:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

এমবেডেড ফিল্ড তার টাইপের নাম ধরে রাখে, তাই `p.Name.first` সবসময় স্পষ্ট রূপ
হিসেবে পাওয়া যায়। প্রোমোশনই আপনাকে `p.first` লিখতে দেয়।

## প্রোমোটেড ফিল্ড আরম্ভ করা

লিটারাল ভেতরের struct হাতে না গড়ে সরাসরি প্রোমোটেড নামগুলো সেট করতে পারে:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

দুই স্টাইলই বৈধ; কয়েকটি এমবেডেড struct একই ফিল্ডের নাম ভাগ করলে স্পষ্ট
`Name: Name{...}` রূপটি পরিষ্কার।

## মেথডের জন্য embedding

Embed করার সাধারণ কারণ মেথড প্রোমোশন। একটি ছোট পুনর্ব্যবহারযোগ্য টাইপ তার
আচরণ সাথে নিয়ে আসে:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note`-এর নিজের `text` আছে আর `Timestamp` থেকে পাওয়া `age_seconds`, কিছু
ঘোষণা না করেই।

## নামের সংঘাত মেটানো

দুটি এমবেডেড টাইপ একই নাম প্রকাশ করলে রেফারেন্সটি দ্ব্যর্থক হয় আর
কম্পাইলার তা প্রত্যাখ্যান করে:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

সমাধান হল ব্যবহারের জায়গায় স্পষ্ট হওয়া:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

বাইরের struct-এ ঘোষিত ফিল্ড একই নামের একক এমবেডেড ফিল্ডের উপর জেতে:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## আরও গভীরে

### বাইরের মেথড প্রোমোটেড মেথডকে ওভাররাইড করে

বাইরের টাইপ এমবেডেড টাইপের মেথডের সমান নামের মেথড ঘোষণা করলে সরাসরি কলে
বাইরেরটি জেতে। এমবেডেড মেথডটি ফিল্ডের নাম দিয়ে পৌঁছানোর মতোই থাকে:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` প্রোমোটেড মেথড, `c.describe()` হল `Child`-এর, আর
`c.Base.describe()` এমবেডেডটির।

### Module জুড়ে এক্সপোর্ট করা সদস্যরা প্রোমোট হয়

অন্য module-এর `pub` struct এমবেড করলে তার `pub` ফিল্ড আর `pub` মেথড
প্রোমোট হয়, ফলে বাইরের টাইপ সেগুলো নিজের মতো ব্যবহার করতে পারে:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### Embedding উত্তরাধিকার নয়

এমবেডেড struct হল struct-এর ভেতরের একটি মান, বেস class নয়। কোনো virtual
dispatch নেই: এমবেডেড মানের উপর মেথড কল সেই মানের নিজের মেথড চালায়। আর
`Timestamp` প্রত্যাশিত জায়গায় `Note` পাঠানো যায় না - বদলে
`note.Timestamp` পাঠান:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

পলিমরফিজম দরকার হলে - একটি ফাংশন কয়েকটি টাইপ গ্রহণ করবে - interface বা
sum type ব্যবহার করুন; দেখুন
[অধ্যায় 6](ch06-enums-and-sum-types.md)।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| দুটি এমবেডেড `value` ফিল্ড থাকা অবস্থায় `o.value` | `` ambiguous field `value` `` | যোগ্যতা দিন: `o.Alpha.value` |
| প্রোমোটেড ফিল্ডকে সাবটাইপ ভাবা | `Note` কোনো `Timestamp` নয় | `note.Timestamp` পাঠান |
| এমবেডেড struct আরম্ভ করতে ভোলা | এটি তার শূন্য মান পায় | `Name: Name{...}` বা প্রোমোটেড ফিল্ডগুলো সেট করুন |
| বাইরের মেথড virtualভাবে ওভাররাইড হয় ভাবা | বাইরের মেথড শুধু নামে জেতে | ভেতরেরটির জন্য `c.Base.describe()` কল করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `struct Outer { Inner }` | `Inner`-কে মান হিসেবে এমবেড করে |
| `Outer{Inner: Inner{...}}` | এমবেডেড মান স্পষ্টভাবে আরম্ভ করে |
| `Outer{field: ...}` | প্রোমোটেড ফিল্ড সরাসরি আরম্ভ করে |
| `o.field` | প্রোমোটেড ফিল্ড অ্যাক্সেস |
| `o.Inner.field` | স্পষ্ট ফিল্ড অ্যাক্সেস |
| `o.method()` | প্রোমোটেড বা ওভাররাইড করা মেথড কল |
| `o.Inner.method()` | এমবেডেড টাইপের মেথড স্পষ্টভাবে কল |

## অনুশীলনী

1. একটি `Rect`-কে `Frame`-এ এমবেড করুন আর `Frame`-এ একটি প্রোমোটেড মেথড দেখান।
2. দুটি struct লিখুন যারা দুজনেই `Timestamp` এমবেড করে, আর প্রতিটিতে `age_seconds` কল করুন।
3. ইচ্ছাকৃত একটি নামের সংঘাত তৈরি করুন আর কলের জায়গায় স্পষ্ট হয়ে সেটি ঠিক করুন।

## পরবর্তী

[অ্যাক্সেস মডিফায়ার](ch05-04-access-modifiers.md)
