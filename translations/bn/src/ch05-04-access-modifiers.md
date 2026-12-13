# অ্যাক্সেস মডিফায়ার

V ডিফল্টভাবে সবকিছু লুকায়। আপনি ঠিক যা ভাগ করতে চান তা খোলেন, দুই
স্তরে: পুরো ঘোষণা, আর আলাদা struct ফিল্ড।

## ঘোষণা নিজের module-এ প্রাইভেট

কোনো ফাংশন, struct, enum, কনস্ট্যান্ট বা টাইপ `pub` চিহ্নিত না হলে শুধু নিজের
module-এর ভিতরেই দেখা যায়:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

একটি পাবলিক ফাংশন প্রাইভেট টাইপ ফেরত দিতে পারে: কলার মানটি আর তার পাবলিক
ফিল্ড ব্যবহার করতে পারে টাইপের নাম না নিয়েই। module কীভাবে সাজানো হয় তা
দেখুন [module সিস্টেম](ch07-01-module-system.md)-এ।

## Struct ফিল্ড: পাঁচটি বিকল্প

struct ফিল্ড ডিফল্টভাবে প্রাইভেট আর অপরিবর্তনীয়। `pub` আর `mut` তা বদলায়,
একটি অংশ-শিরোনাম হিসেবে বা একটি ফিল্ডের আগে inline:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

Inline মডিফায়ার ঘোষণার ক্রম ধরে রাখে:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

একটি inline মডিফায়ার শুধু সেই ফিল্ডে (বা কমা-বিভক্ত গোষ্ঠীতে) প্রযোজ্য;
পরের ফিল্ডগুলো আবার অংশের নিয়মে ফেরে।

## প্রতিটি সমন্বয় কী অনুমোদন করে

| ফিল্ড মডিফায়ার | একই module | অন্য module |
|---|---|---|
| (কোনোটি নেই) | পড়া | কোনো অ্যাক্সেস নেই |
| `mut` | পড়া + লেখা | কোনো অ্যাক্সেস নেই |
| `pub` | পড়া | পড়া |
| `pub mut` | পড়া + লেখা | পড়া + লেখা |
| `__global` | পড়া + লেখা | পড়া + লেখা |

একটি ফিল্ড লেখার যোগ্য শুধু যদি এটি `mut` বা `pub mut` (বা `__global`) হয়:
*ভেরিয়েবল* `mut` ঘোষণা করাই যথেষ্ট নয়। শুধু `pub` সর্বত্রই রিড-অনলি, এমনকি
নিজের module-এর ভেতরেও।

`__global` ইচ্ছাকৃতভাবে কুরূপ - এটি এক ধরনের global-ঘেঁষা এস্কেপ হ্যাচ আর
সুপারিশ করা হয় না।

## একটি পূর্ণ উদাহরণ

নিচের সবকিছু এক module, তাই প্রতিটি ফিল্ডে পৌঁছানো যায়:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

অন্য module থেকে একই struct ভিন্নভাবে পড়া যায়:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## মেথডেরও ভিজিবিলিটি আছে

একটি মেথড অন্য যেকোনো ফাংশনের মতোই `pub`:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## আরও গভীরে

- ভিজিবিলিটি module অনুযায়ী যাচাই হয়, ফাইল অনুযায়ী নয়: একই module-এর দুটি ফাইল অ্যাক্সেস ভাগ করে।
- struct-এর `pub` আর তার ফিল্ডের `pub` আলাদা - পাবলিক struct-এরও প্রাইভেট ফিল্ড থাকতে পারে।
- প্রাইভেট ফিল্ড module-এর ভিতর থেকে struct লিটারাল দিয়ে আরম্ভ করা যায়; বাইরে থেকে লিটারাল তাদের নাম দিতে পারে না।
- সাম্প্রতিক V inline ফিল্ড মডিফায়ারও (`pub mut d int`) অনুমোদন করে, যা vfmt সংরক্ষণ করে।

## সাধারণ ভুল

| ভুল | কেন | সমাধান |
|---|---|---|
| অন্য module থেকে `u.name` | প্রাইভেট ফিল্ড শুধু module-এর | একটি পাবলিক মেথড যোগ করুন |
| Struct `pub`, ফিল্ড নয় | ফিল্ডের নিজের ভিজিবিলিটি আছে | ফিল্ডগুলোও চিহ্নিত করুন |
| `mut` ফিল্ড এক্সপোর্ট করবে ভাবা | `mut` module-প্রাইভেট | `pub mut` ব্যবহার করুন |
| `pub` ফিল্ডে লেখা | `pub` সর্বত্র রিড-অনলি | `pub mut` ব্যবহার করুন |

## অনুশীলনী

1. একটি `BankAccount` সংজ্ঞায়িত করুন যার balance প্রাইভেট, `pub` মেথড `balance()` আর `deposit()` সহ।
2. struct-এর `pub` কী প্রকাশ করে আর কী করে না তা ব্যাখ্যা করুন।
3. `__global` কেন এভাবে লেখা?

## পরবর্তী

[অধ্যায় 6: Enum এবং sum type](ch06-enums-and-sum-types.md)
