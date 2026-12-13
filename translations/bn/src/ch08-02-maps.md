# ম্যাপ

একটি ম্যাপ হল key/value জোড়ার কালেকশন: প্রতিটি key একবার আসে, আর ম্যাপে কত এন্ট্রি আছে তা নির্বিশেষে key খোঁজা দ্রুত। টাইপ `map[K]V`, যেখানে `K` কী টাইপ আর `V` মান টাইপ।

কিছু গোনা, গ্রুপ করা, বা কোনো নামের নিচে কিছু মনে রাখার সময় ম্যাপ সঠিক হাতিয়ার। তাদের ইটারেশন ক্রম এমন এক খুঁটিনাটি যা ভরসা করা উচিত নয়, আর এই একটাই সত্য তাদের বাকি সবকিছুর চেয়ে বেশি বাগ ঘটায়।

## মূল বিষয়

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

প্রথম লাইন খালি ম্যাপ তৈরি করে। অ্যাসাইনমেন্ট ঢোকায় বা প্রতিস্থাপন করে, `.len`
এন্ট্রি গোনে, আর কখনো সেট না করা key পড়লে `V`-এর শূন্য মান পাওয়া যায় -
এখানে `0`। শেষ আচরণটি ইচ্ছাকৃত: এতে আগে চেক না করেই কাউন্টার লেখা যায়
`m[k]++`।

লিটারাল এক এক্সপ্রেশনে ম্যাপ পূরণ করে:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### Key কি ছিল?

শূন্য মানের কারণে সংরক্ষিত শূন্য আর অনুপস্থিত key আলাদা বোঝা যায় না। যেখানে এটি দরকার সেখানে `in` দিয়ে সদস্যপদ পরীক্ষা করুন, বা `or` দিয়ে পড়ুন:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` প্যানিক করত - `V panic: map key does not exist` - কারণ `!`
key উপস্থিত থাকার দাবি করে। অনুপস্থিতি স্বাভাবিক হলে `or` ব্যবহার করুন, আর
`!` শুধু যখন অনুপস্থিতি এমন বাগ যা শুনতে চান।

### লেখা

লিখতে `mut` লাগে। বিদ্যমান key-তে অ্যাসাইন করলে মান প্রতিস্থাপিত হয়:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### ইটারেট করা

ম্যাপ ইটারেশনে একটি key আর একটি মান পাওয়া যায়। দুটোই ঘোষণা করতে হবে -
যেটি দরকার নেই তার জন্য `_` ব্যবহার করুন:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` কম্পাইল এরর: `declare a key and a value variable when
ranging a map`।

**ইটারেশন ক্রমে ভরসা করবেন না।** V-এর ডকুমেন্টেশন এখন সন্নিবেশ ক্রম বর্ণনা
করে, কিন্তু সেই নিশ্চয়তা স্পষ্টভাবে বদলানোর অনুমতি পেয়েছে, তাই কোন key আগে
আসে তার উপর কখনো লজিক গড়বেন না। আউটপুট স্থিতিশীল দরকার হলে keyগুলো সংগ্রহ করে
সাজান:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### মোছা আর খালি করা

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## যেকোনো টাইপের মান

ম্যাপের মান নিজেই একটি কালেকশন হতে পারে, এভাবেই গ্রুপিং আর গোনা সাধারণত লেখা হয়:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

অনুপস্থিত key-তে `words['a']` খালি অ্যারে হিসেবে পড়া হয়, তারপর `<<` তা পূরণ
করে - লেখার ফলে এন্ট্রি তৈরি হয়। নেস্টেড ম্যাপ লেখার সময় একই আচরণ করে:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

অনুপস্থিত নেস্টেড key পড়লে তবুও শূন্য মান পাওয়া যায়, তাই
`m['missing']['x']` হয় `0`; শুধু লেখাই ভেতরের ম্যাপ তৈরি করে।

## ম্যাপ রেফারেন্স

ম্যাপ ভেরিয়েবল ভাগ করা ডেটার দিকে পয়েন্ট করে, আর V 0.5.3 অ্যাসাইনমেন্ট দিয়ে সেই রেফারেন্স কপি করতে দেয় না:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

স্বাধীন কপির জন্য `.clone()` ব্যবহার করুন, বা ম্যাপটি ফাংশনে পাঠান:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

struct-এ রাখা ম্যাপ যে ফিল্ডটি পড়ে তার সাথে ভাগ হয়:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Key

সমর্থিত key টাইপের মধ্যে আছে স্ট্রিং, ইন্টিজার, বুলিয়ান, rune, enum আর ফ্লোট:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

struct সমর্থিত key টাইপ নয়: `map key type 'Key' not supported`। 0.5.3-এ অ্যারে key হিসেবে গৃহীত, কিন্তু তারা বিষয়বস্তুর বদলে পরিচয় অনুযায়ী hash করে - `[1, 2]`-এর নিচে রাখা আর নতুন `[1, 2]` লিটারাল দিয়ে খোঁজা সেই এন্ট্রি পায় না। বদলে স্ট্রিং, ইন্টিজার বা enum key ব্যবহার করুন।

## আরও গভীরে

- **ক্রম এমন খুঁটিনাটি যার উপর নির্ভর করা উচিত নয়।** আজ এটি সন্নিবেশক্রম অনুসরণ করে, কিন্তু ডকুমেন্টেশন তা বদলানোর অনুমতি দেয়; যেকোনো ক্রমকে দুর্ঘটনা ভাবুন।
- **`keys()` আর `values()` ম্যাপের ইটারেশন ক্রম অনুসরণ করে**, যার উপর নির্ভর করা উচিত নয়; আউটপুটে ব্যবহারের আগে সাজান।
- **সমতা বিষয়বস্তু তুলনা করে।** দুই ম্যাপের একই key আর মান, নেস্টেড মানসহ থাকলে `m == n` সত্য:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **ইটারেট করার সময় মোছা বা ঢোকানো** সহজে ভুল হয়। আগে keyগুলো সংগ্রহ করুন, তারপর মছুন বা আপডেট করুন।
- **`for k, mut v in m` জায়গাতেই মান সম্পাদনা করে**, যা ম্যাপ স্বাভাবিক করার জন্য সুবিধাজনক:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **ম্যাপ লুকআপ হল hash লুকআপ।** গড় খরচ এন্ট্রির সংখ্যার সাথে বাড়ে না, এজন্যই সদস্যপদের জন্য অ্যারে স্ক্যান করার চেয়ে ম্যাপ ভালো।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` বা `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, বা ফাংশনে পাঠান |
| ম্যাপ ইটারেশন ক্রমে নির্ভর | ডকুমেন্টেশন ক্রম বদলানোর অনুমতি দেয় | আগে key সাজান |
| অনুপস্থিত key-কে এরর ভাবা | শূন্য মান পাবেন, বা `!` দিয়ে প্যানিক | `in` বা `or` ব্যবহার করুন |
| `m['missing']!` | `V panic: map key does not exist` | `or { ... }` ব্যবহার করুন |
| key হিসেবে struct | `map key type 'Key' not supported` | স্ট্রিং বা enum ব্যবহার করুন |
| key হিসেবে অ্যারে দিয়ে বিষয়বস্তুর সমতা প্রত্যাশা | লুকআপ পরিচয় অনুযায়ী; নতুন লিটারাল মিস করে | স্ট্রিং key ব্যবহার করুন |
| `mut` ছাড়া ম্যাপে লেখা | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `map[K]V{}` | খালি ম্যাপ |
| `{'a': 1, 'b': 2}` | লিটারাল (টাইপ অনুমিত) |
| `m[k]` | পড়া, অনুপস্থিত হলে শূন্য মান |
| `m[k] = v` | ঢোকানো বা প্রতিস্থাপন (`mut` দরকার) |
| `m[k]++` | শূন্য থেকে শুরু করে বাড়ানো |
| `k in m`, `k !in m` | সদস্যপদ |
| `m[k] or { default }` | ফলব্যাকসহ পড়া |
| `m[k]!` | পড়া, অনুপস্থিত হলে প্যানিক |
| `m.len` | এন্ট্রির সংখ্যা |
| `m.delete(k)`, `m.clear()` | একটি / সব সরানো |
| `m.keys()`, `m.values()` | Key / মান (ক্রমে নির্ভর করবেন না) |
| `m.clone()` | স্বাধীন কপি |
| `m == n` | বিষয়বস্তুর সমতা |
| `for k, v in m`, `for k, mut v in m` | ইটারেট (ক্রমে নির্ভর করবেন না) |

## অনুশীলনী

1. `fn invert(m map[string]int) map[int]string` লিখুন।
2. স্ট্রিংয়ের slice-এ সবচেয়ে বেশি আসা শব্দ রিপোর্ট করা ফাংশন লিখুন।
3. একটি অ্যারের নিচে রাখা আর সমান লিটারাল দিয়ে খোঁজার সময় `map[[]int]bool` কী
   করে তা অনুমান করুন, তারপর যাচাই করে ফলাফল ব্যাখ্যা করুন।

## পরবর্তী

[স্ট্রিং](ch08-03-strings.md)
