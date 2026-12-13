# অধ্যায় 9: এরর হ্যান্ডলিং

বেশিরভাগ ভাষায় ব্যর্থতা হল exception: এটি স্ট্যাক খুলে ফেলে আর যেকোনো জায়গায় পৌঁছাতে পারে। V-তে ব্যর্থতা একটি মান, আর কলারকে তা সামলাতে হয়। দুইটি আকৃতি আছে:

- **Option** `?T` - হয় একটি `T` নয়তো `none`। যখন একমাত্র কাজের উত্তর "কিছু নেই" তখন এটি ব্যবহার করুন।
- **Result** `!T` - হয় একটি `T` নয়তো একটি এরর। কিছু ভুল হয়ে গেলে আর কলার কেন জানতে চাইতে পারে তখন এটি ব্যবহার করুন।

কম্পাইলার দুটোই অনুসরণ করে, তাই ব্যর্থ হতে পারে এমন কলের মান সামলানো বা প্রোপাগেট না করে ব্যবহার করা যায় না। এই অধ্যায়ে দুই টাইপ, সেগুলো সামলানো `or` ব্লক, আর নিজের এরর টাইপ সংজ্ঞায়িত করা। এর তিনটি অংশ প্রতিটি ভাগ বিস্তারিত দেখে।

## মূল বিষয়

option ফাংশন মান বা `none` ফেরত দেয়:

```v
struct User {
    id   int
    name string
}

fn find_user(id int) ?User {
    if id == 0 {
        return none
    }
    return User{id: id, name: 'Alice'}
}

fn main() {
    user := find_user(0) or {
        println('User not found')
        return
    }
    println(user.name)
}
```
```output
User not found
```

result ফাংশন মান বা একটি এরর ফেরত দেয়:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

## দুই আকৃতি, এক ধারণা

| | Option `?T` | Result `!T` |
|---|---|---|
| সফল মান | `T` | `T` |
| ব্যর্থতার মান | `none` | একটি `IError` |
| প্রোপাগেট | `?` দিয়ে | `!` দিয়ে |
| সামলানো | `or { }`, `if` guard | `or { }`, `if` guard |

দুটোর জন্য সামলানোর সিনট্যাক্স একই। যা আলাদা তা হল ব্যর্থতার মান: `none` কোনো তথ্য বহন করে না, এরর একটি বার্তা আর একটি কোড বহন করে।

## ব্যর্থতা সামলানো

`or { }` হল কাজের ঘোড়া। ব্লকটি শুধু ব্যর্থতায় চলে, আর তার শেষ এক্সপ্রেশন ফলব্যাক মান:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

ব্লকটি মান উৎপন্ন করার বদলে ফাংশন ছাড়তেও পারে:

- `or { return }` - ছেড়ে দিন, যে ফাংশনে রিটার্ন মান নেই সেখানে।
- `or { return none }` - `?T` ফাংশনে ব্যর্থতাকে `none`-এ বদলান।
- `or { return err }` - `!T` ফাংশনে ব্যর্থতা অপরিবর্তিত এগিয়ে দিন।
- `or { panic(err) }` - বাতিল করুন, ব্যর্থতা পুনরুদ্ধারযোগ্য না হলে।

`if` guard সফল হলে unwrap করে আর ব্যর্থতাকে নিজের শাখা দেয়:

```v
import strconv

fn main() {
    if n := strconv.atoi('42') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
    if n := strconv.atoi('4x') {
        println('ok ${n}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 42
bad: strconv.atoi: parsing "4x": invalid radix 10 character
```

## প্রোপাগেট করা

option ফাংশনের ভিতরে কলের পরে `?` উপরে `none` ফেরত পাঠায়। result ফাংশনের ভিতরে `!` উপরে এরর ফেরত পাঠায়:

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

```v
import strconv

fn double(s string) !int {
    n := strconv.atoi(s)!
    return n * 2
}

fn main() {
    println(double('21') or { -1 })
    println(double('x') or { -1 })
}
```
```output
42
-1
```

`?` শুধু option প্রোপাগেট করে আর `!` শুধু result। কম্পাইলার যাচাই করে কলার মিলতে টাইপ ফেরত দেয়।

## আরও গভীরে

- **`err`-এর একটি স্কোপ আছে।** এটি শুধু `or` ব্লকের ভিতরে বা `if` guard-এর `else`
  শাখায় থাকে। এটি `IError`, `msg()` আর `code()` সহ।
- **`main` ব্যর্থ হতে পারে না।** `fn main() !` কম্পাইল এরর ("function `main`
  cannot return values"), তাই `main`-এর ভিতরেই result সামলান।
- **Option বুলিয়ান নয়।** `x` যদি `?int` হয় তবে `if x` কম্পাইল এরর;
  `if x != none`, `if` guard, বা `or` ব্যবহার করুন।
- **`match` unwrap করে না।** `match opt { none { } else { } }`-এ
  `else` শাখা এখনো option ধরে, মান নয়।
- **Channel ব্যর্থতা বহন করতে পারে।** `ch.close(error('producer stopped'))`
  করলে বাফার খালি হওয়ার পর `<-ch or { }` সেই এররকে `err` হিসেবে দেখায়।

যে ব্যর্থতা সামলাতে পারেন না তা প্রোগ্রামারের ভুল, আর তার জন্য `panic` সঠিক
হাতিয়ার: অসম্ভব অবস্থা, ভাঙা invariant। কলার যুক্তিসঙ্গতভাবে পুনরুদ্ধার করতে
পারে এমন সবকিছুর জন্য এরর ফেরত দিন: অনুপস্থিত ফাইল, খারাপ ইনপুট, ব্যর্থ
রিকোয়েস্ট। স্ট্যান্ডার্ড লাইব্রেরির I/O এরর ফেরত দেয়; `panic` রাখুন এমন
অবস্থার জন্য যা কখনো ঘটা উচিত নয়।

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `f` যখন `!T` বা `?T` ফেরত দেয় তখন `x := f()` | কম্পাইল এরর: কলে `or` ব্লক বা `!`/`?` লাগে | `or { ... }` যোগ করুন বা প্রোপাগেট করুন |
| স্টেটমেন্ট হিসেবে result ফেলে দেওয়া | ওয়ার্নিং: এতে `or` ব্লক বা `!` থাকা উচিত | সামলান |
| `x` যখন `?int` তখন `if x` | কম্পাইল এরর: non-bool type `?int` used as if condition | `if x != none`, বা `if` guard |
| `or { none }` | কম্পাইল এরর: `or` ব্লকে `T` টাইপের মান দিতে হবে | `or { return none }` |
| Result-এ `r()?` | ডিপ্রিকেশন এরর: Result-কে Option-এর মতো প্রোপাগেট | `r()!` ব্যবহার করুন |
| Option-এ `o()!` | কম্পাইল এরর: Result প্রোপাগেট করতে কলে Result ফেরত দিতে হবে | `o()?` বা `or` ব্যবহার করুন |
| `fn main() !` | কম্পাইল এরর: `main` মান ফেরত দিতে পারে না | `main`-এর ভিতরে এরর সামলান |
| `or`/`else`-এর বাইরে `err` ব্যবহার | নাম অনির্ধারিত | কোডটি ব্লকে সরান |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `?T` | Option: একটি `T` বা `none` |
| `!T` | Result: একটি `T` বা একটি `IError` |
| `!` | সফল মান ছাড়া Result |
| `none` | মানের অনুপস্থিতি |
| `error('message')` | বার্তাসহ এরর মান |
| `error_with_code('message', code)` | বার্তা ও কোডসহ এরর মান |
| `x or { fallback }` | Unwrap, বা ব্লক চালায় |
| `x?` | `none` প্রোপাগেট করে (কলার `?T` ফেরত দেয়) |
| `x!` | এরর প্রোপাগেট করে (কলার `!T` ফেরত দেয়) |
| `if x := f() { } else { }` | সফল শাখায় unwrap |
| `if x != none { }` | option যাচাই করে, শাখার ভিতরে unwrapped |
| `err` | `or`/`else`-এর ভিতরের ব্যর্থতা |
| `err.msg()`, `err.code()` | এররের বার্তা আর কোড |

## অনুশীলনী

1. `half(n int) ?int` লিখুন যা বিজোড় `n`-এর জন্য `none` দেয়। একবার
   `or { 0 }` দিয়ে আর একবার `or { return }` দিয়ে কল করুন।
2. `os.read_file`-এর চারপাশে `read_text(path string) !string` লিখুন। এটি
   `or { panic(err) }` আর একটি ফলব্যাক স্ট্রিং দিয়ে কল করুন।
3. `?int` ফাংশনের ভিতর থেকে `!int` ফাংশন কল করুন। কম্পাইলারের এরর পড়ুন,
   তারপর `or { return none }` দিয়ে ঠিক করুন।

এই অধ্যায়ের বাকি অংশ প্রতিটি টুকরো একে একে দেখে:
[option টাইপ](ch09-01-option-type.md), [result টাইপ](ch09-02-result-type.md),
আর [কাস্টম এরর](ch09-03-custom-errors.md)।
