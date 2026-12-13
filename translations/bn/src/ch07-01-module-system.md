# Module সিস্টেম

একটি V প্রোগ্রাম হল module-এর সেট। একটি module হল `.v` ফাইলের ডিরেক্টরি যা একটি namespace ভাগ করে: সেই ডিরেক্টরির প্রতিটি ঘোষণা বাকি সবগুলোকে দেখে, কোন ফাইলে আছে তা নির্বিশেষে। Import module-গুলোকে জুড়ে দেয়, আর module-এর নামই ডটের আগে লেখা হয়।

এই নকশাই V প্রজেক্টকে বড় হওয়ার সাথে সাথে পাঠযোগ্য রাখে। দায়িত্ব অনুযায়ী কোড ফোল্ডারে ভাগ করুন, প্রতিটি ফোল্ডার একটি namespace পায়, আর একটি ফাইল অন্য ফোল্ডারে পৌঁছাতে পারে শুধু স্পষ্ট `import` দিয়ে।

## মূল বিষয়

### একটি প্রোগ্রাম একটি module

প্রতিটি `.v` ফাইল একটি module-এর অন্তর্গত। এন্ট্রি পয়েন্ট হল `main` module-এর `fn main()`, আর module ঘোষণা ছাড়া ফাইল `main`-এর অংশ:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

ঘোষণাটি লিখে দেওয়াও অনুমোদিত, আর কাজে লাগে যখন ফাইলটি স্পষ্টভাবে এন্ট্রি পয়েন্ট নয়:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### একটি module import করা

`import` অন্য module-কে ফাইলে নিয়ে আসে। এরপর module নাম দিয়ে তার পাবলিক ঘোষণাগুলো কল করুন:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

Import প্রতি প্রজেক্টে নয়, প্রতি ফাইলে। একই module-এর অন্য ফাইলকেও `math` ব্যবহার করতে হলে নিজের `import` লিখতে হবে।

### আপনার নিজের module

একটি module আপনার কোডের পাশের ডিরেক্টরি মাত্র:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` module ঘোষণা করে আর বাইরে কী ব্যবহার করা যাবে তা `pub` দিয়ে চিহ্নিত করে:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` একই module-এর দ্বিতীয় ফাইল। এটি namespace ভাগ করে, তাই কিছু import না করেই `add` আর `secret` কল করে:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` module-এর নাম দিয়ে ডিরেক্টরি import করে:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### একটি প্রজেক্ট চালানো

দুটি ভিন্ন কমান্ড আছে, আর পার্থক্যটি গুরুত্বপূর্ণ:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` হল প্রজেক্ট কমান্ড। `main.v` যদি `util.v`-তে থাকা helper কল করে, শুধু `v run .` সেটি দেখে; `v run main.v` বলে `unknown function: helper`। বহু-ফাইল প্রোগ্রাম বানাতে `v run .` ব্যবহার করুন।

### নির্বাচিত import আর alias

পূর্ণ import-ই একমাত্র রূপ নয়। কোঁকড়া বন্ধনী নির্দিষ্ট নাম স্কোপে আনে, আর `as` module-এর নাম বদলায়:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

নির্বাচিত import-ও module import - কম্পাইলার যাচাই করে আপনার তালিকাভুক্ত প্রতিটি নাম আছে এবং পাবলিক।

### সাবমডিউল

module ডিরেক্টরির ভেতরের ডিরেক্টরি হল সাবমডিউল। তার module নাম তার নিজের ডিরেক্টরির নাম, আর import পাথ সেগুলো ডট দিয়ে জোড়ে:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

import পাথ `shapes.circle`, কিন্তু কল করার নাম শেষ অংশটি: `circle.area`, `shapes.circle.area` নয়।

### v.mod

`v.mod` প্রজেক্টের রুট চিহ্নিত করে আর তাকে বর্ণনা করে:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

সাধারণ বিল্ডে এটি লাগে না - `v run .` এটি ছাড়াই একটি ফোল্ডার কম্পাইল করে - কিন্তু VPM, `v link` আর ডিপেন্ডেন্সি রিজলিউশন এটি পড়ে, তাই ভাগ করা বা ইনস্টল করা হবে এমন প্রতিটি প্রজেক্টে এটি থাকা উচিত। `dependencies` তালিকাটিই আর্গুমেন্ট ছাড়া `v install` ইনস্টল করে।

### Module আরম্ভকরণ

একটি module `fn init()` ঘোষণা করতে পারে। module import হলে এটি একবার চলে, `main`-এর আগে:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

`init` ছোট রাখুন। এটি import-এর পার্শ্বপ্রতিক্রিয়া হিসেবে চলে, যা এমন কাজের জন্য খারাপ জায়গা যা কলার আশা না করতে পারে।

## আরও গভীরে

- **প্রতি moduleে এক namespace।** ডিরেক্টরির সব ফাইল তা ভাগ করে। ফাইলের ক্রম গুরুত্বপূর্ণ নয়, আর `calc.v`-এর প্রাইভেট helper `extra.v` থেকে কলযোগ্য।
- **module নাম ডিরেক্টরির নামের সাথে মিলতে হবে।** `calc` ডিরেক্টরির ফাইলে `module maths` লিখলে ব্যর্থ হয় `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` দিয়ে।
- **সার্চ পাথ** হল প্রজেক্ট ফোল্ডার, `vlib` (স্ট্যান্ডার্ড লাইব্রেরি), আর গ্লোবাল module ফোল্ডার (VMODULES)। এজন্যই `import math` স্ট্যান্ডার্ড লাইব্রেরি খুঁজে পায় আর `import calc` আপনার ফোল্ডার।
- **কম্পাইল-টাইম লোকেশন কনস্ট্যান্ট।** `@MOD` বর্তমান module নাম আর `@FILE` বর্তমান ফাইল পাথ:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  লাইব্রেরি module-এ `@MOD` সেই module-এর নাম প্রিন্ট করে; প্রোগ্রামে `main`।
- **ডকুমেন্টেশন ভিজিবিলিটি অনুসরণ করে।** `v doc calc` module-এর পাবলিক API প্রিন্ট করে - `pub` কনস্ট্যান্ট, ফাংশন, টাইপ আর মেথড - যা একটি module আসলে কী প্রকাশ করে তা দ্রুত দেখার উপায় করে।
- **স্ট্যান্ডার্ড লাইব্রেরির নাম পুনরায় ব্যবহার করবেন না।** `math` নামের লোকাল module C-স্তরে `vlib/math`-এর সাথে সংঘাত করে (`conflicting types for 'math__abs'`)। প্রজেক্ট-নির্দিষ্ট নাম নিন।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `calc` নামের ডিরেক্টরিতে `module maths` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | module নাম ডিরেক্টরির নামের সমান করুন |
| helper `util.v`-তে থাকা অবস্থায় `v run main.v` | `unknown function: helper` | `v run .` ব্যবহার করুন |
| module import করে কখনো ব্যবহার না করা | ওয়ার্নিং: `module 'os' is imported but never used` | import সরান, বা লিখুন `import os as _` |
| স্ট্যান্ডার্ড লাইব্রেরির নামে module রাখা | বিল্ডের সময় C-স্তরের টাইপ সংঘাত | অনন্য module নাম বেছে নিন |
| `import shapes.circle`-এর জন্য `shapes.circle.area()` কল | `shapes`-এ `unknown function` | `circle.area()` কল করুন |
| import করা ফাংশনে `pub` ভুলে যাওয়া | `function ... is private` | ঘোষণাটি `pub` চিহ্নিত করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `module name` | এই ফাইলের module ঘোষণা ( `main`-এর জন্য ঐচ্ছিক) |
| `import m` | module `m` import করে, `m.fn()` হিসেবে কল |
| `import m { a, b }` | module `m` import করে `a` আর `b` স্কোপে আনে |
| `import m as x` | module `m` import করে, `x.fn()` হিসেবে কল |
| `import parent.child` | সাবমডিউল import করে, `child.fn()` হিসেবে কল |
| `pub fn f()` | ফাংশন অন্য module-এ এক্সপোর্ট করে |
| `pub const c = 1` | কনস্ট্যান্ট এক্সপোর্ট করে |
| `pub struct S {}` | টাইপ এক্সপোর্ট করে |
| `fn init()` | module import হলে একবার চলে |
| `@MOD` / `@FILE` | বর্তমান module নাম / ফাইল পাথ |
| `v run .` | বর্তমান ডিরেক্টরির main module বিল্ড ও রান করে |
| `v run file.v` | একটি ফাইল বিল্ড ও রান করে |
| `v doc m` | module `m`-এর পাবলিক API প্রিন্ট করে |

## অনুশীলনী

1. `pub fn hello(name string) string` দিয়ে একটি `greet` module বানান, `main.v` থেকে import করুন, আর `v run .` দিয়ে প্রজেক্ট চালান।
2. একটি প্রোগ্রামকে একই module-এর দুই ফাইলে ভাগ করুন: `util.v`-তে প্রাইভেট helper যা `main.v` ব্যবহার করে। নিশ্চিত করুন `v run main.v` ফেল করে আর `v run .` সফল হয়।
3. একটি `shapes/circle` সাবমডিউল যোগ করে `shapes.circle` হিসেবে import করুন। ব্যাখ্যা করুন কেন কলটি `circle.area(2)` আর `shapes.circle.area(2)` নয়।

## পরবর্তী

[ভিজিবিলিটি](ch07-02-visibility.md)
