# ভিজিবিলিটি

একটি module একটি সীমানা, আর ভিজিবিলিটি ঠিক করে কী সেটি পেরোবে। V ডিফল্টভাবে সবকিছু লুকায়: `pub` চিহ্নিত না করা পর্যন্ত একটি ঘোষণা শুধু নিজের module-এর ভিতরে ব্যবহারযোগ্য। সেই ডিফল্ট ইচ্ছাকৃত - লেখক না খুললে module-এর পৃষ্ঠতল ছোট থাকে - আর কম্পাইলার প্রতিটি ব্যবহারের জায়গায় তা প্রয়োগ করে।

## মূল বিষয়

একটি ছোট লাইব্রেরি module আর তাকে import করা একটি প্রোগ্রাম দিয়ে শুরু করি:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` তবুও চলে - `answer` module-এর ভিতর থেকে এটি কল করে - কিন্তু `lib`-এর বাইরের কোড এর নাম দিতে পারে না।

### টাইপেরও ভিজিবিলিটি আছে

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

`main` থেকে `lib.User` আর `lib.Role` ব্যবহারযোগ্য; `lib.Session` আর
`lib.Secret` নয়:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### মেথড

মেথড receiver সহ ফাংশন, তাই অন্য যেকোনো কিছুর মতোই `pub` নেয়:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

অন্য module থেকে `inc` কলযোগ্য আর `reset` নয়
(`method 'lib.Counter.reset' is private`)।

### ফিল্ড

Struct ফিল্ডের নিজের ভিজিবিলিটি আছে, struct-এর থেকে স্বাধীন। মডিফায়ারগুলো
অংশ-শিরোনাম বা inline উপসর্গ:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

মালিক module-এর ভিতরে প্রতিটি ফিল্ডে পৌঁছানো যায়। অন্য module থেকে একই struct
খুব আলাদা পড়া যায়:

| ফিল্ড মডিফায়ার | একই module | অন্য module |
|---|---|---|
| (কোনোটি নেই) | পড়া + লেখা | কোনো অ্যাক্সেস নেই |
| `mut` | পড়া + লেখা | কোনো অ্যাক্সেস নেই |
| `pub` | পড়া + লেখা | পড়া |
| `pub mut` | পড়া + লেখা | পড়া + লেখা |

দুটি সারি মানুষকে অবাক করে:

- `pub` পাবলিক কিন্তু module-এর বাইরে **রিড-অনলি**। এতে অ্যাসাইন করলে ব্যর্থ হয়
  `field 'b' of struct 'lib.Mixed' is immutable` দিয়ে।
- `pub mut` module-এর বাইরে পাবলিক **ও লেখার যোগ্য**। এটি "শুধু মূল module-এ
  মিউটেবল" নয়।

Struct লিটারালও একই নিয়ম মানে। অন্য module থেকে `pub` আর `pub mut` ফিল্ড সেট
করা যায়, কিন্তু প্রাইভেট ফিল্ডের নাম দিলে ব্যর্থ হয়
`cannot access private field 'a' on 'lib.Mixed'` দিয়ে।

## আরও গভীরে

- **ভিজিবিলিটি module অনুযায়ী, ফাইল অনুযায়ী নয়।** `lib/`-এর দুই ফাইল
  অ্যাক্সেস ভাগ করে। `lib.v`-এর প্রাইভেট ফাংশন একই ডিরেক্টরির `other.v` থেকে কলযোগ্য।
- **`v doc` হল API দৃশ্য।** `v doc lib` শুধু এক্সপোর্ট করা ঘোষণা প্রিন্ট
  করে: পাবলিক কনস্ট্যান্ট, ফাংশন, টাইপ, ফিল্ড আর মেথড। সেই আউটপুটে কিছু
  না থাকলে অন্য module তা ব্যবহার করতে পারে না।
- **এরর module পাথের নাম দেয়।** বার্তায় পুরো পাথ থাকে, যেমন
  `function 'modC.lib.priv_fn' is private`, যা নির্ভুল কিন্তু লম্বা।
- **টাইপের `pub` আর তার ফিল্ডের `pub` আলাদা।** প্রাইভেট ফিল্ডসহ পাবলিক struct
  স্বাভাবিক: কলার এটি ধরে ও পাঠাতে পারে, কিন্তু লুকানো অবস্থা শুধু আপনার
  module পড়তে বা লিখতে পারে।
- **টাইপ alias স্বচ্ছ।** 0.5.3-এ অনির্ধারিত `type Alias = string`-ও অন্য module
  থেকে রিজলভ হয়, কারণ alias তার অন্তর্নিহিত টাইপ দিয়ে প্রতিস্থাপিত হয়। তবু
  `pub` চিহ্নিত করুন: `v doc` প্রাইভেট alias বাদ দেয়, তাই এটি ডকুমেন্টেড API-এর অংশ নয়।
- **`pub mut` ফিল্ডের চেয়ে মেথড পছন্দ করুন।** পাবলিক মিউটেবল ফিল্ড যেকোনো
  importer-কে আপনার invariant ভাঙতে দেয়। প্রাইভেট ফিল্ড আর `pub fn` মেথড
  চেকগুলো এক জায়গায় রাখে।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| অন্য module থেকে প্রাইভেট ফাংশন কল | `function 'lib.priv_fn' is private` | `pub` চিহ্নিত করুন, বা পাবলিক র‍্যাপার দিন |
| প্রাইভেট কনস্ট্যান্ট পড়া | `constant 'lib.priv_c' is private` | `pub` যোগ করুন |
| প্রাইভেট struct ব্যবহার | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | `pub struct` ঘোষণা করুন |
| প্রাইভেট ফিল্ড পড়া | `field 'lib.Mixed.a' is not public` | ফিল্ডটি `pub` চিহ্নিত করুন |
| `pub` ফিল্ডে লেখা | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut` বা setter মেথড ব্যবহার করুন |
| `mut` ফিল্ড এক্সপোর্ট করবে ভাবা | অন্য module তখনো দেখতে পারে না | `pub mut` ব্যবহার করুন |
| লিটারালে প্রাইভেট ফিল্ডের নাম দেওয়া | `cannot access private field 'a' on 'lib.Mixed'` | constructor ফাংশন ব্যবহার করুন |
| প্রাইভেট মেথড কল | `method 'lib.PubStruct.priv_method' is private` | মেথডে `pub` যোগ করুন |

## রেফারেন্স

| ঘোষণা | module-এর বাইরে দৃশ্যমান? |
|---|---|
| `fn f()` | না |
| `pub fn f()` | হ্যাঁ |
| `const c = 1` | না |
| `pub const c = 1` | হ্যাঁ |
| `struct S {}` | না |
| `pub struct S {}` | হ্যাঁ |
| `enum E {}` / `pub enum E {}` | না / হ্যাঁ |
| `type A = int` / `pub type A = int` | Alias দুইভাবেই রিজলভ হয়; `pub` এটি ডকুমেন্ট করে |
| `fn (s S) m()` | না |
| `pub fn (s S) m()` | হ্যাঁ |

## অনুশীলনী

1. প্রাইভেট `balance` ফিল্ড আর পাবলিক `balance()` ও `deposit()` মেথডসহ একটি
   `bank` module বানান। `main` থেকে balance বদলানোর চেষ্টা করুন আর এররটি পড়ুন।
2. একই struct-এ একটি `pub` ফিল্ড আর একটি `pub mut` ফিল্ড যোগ করুন। অন্য
   module থেকে আবিষ্কার করুন কোনটিতে অ্যাসাইন করা যায় আর কোনটিতে যায় না।
3. আপনার module-এ `v doc` চালান আর এর আউটপুট সোর্সের সাথে তুলনা করুন। কোন
   ঘোষণাগুলো অদৃশ্য হয়ে গেল?

## পরবর্তী

[VPM](ch07-03-vpm.md)
