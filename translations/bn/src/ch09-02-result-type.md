# Result টাইপ

একটি result এমন মান যা ব্যর্থতা বহন করতে পারে: `!T` হল হয় একটি `T` নয়তো একটি এরর। Exception-এর বিপরীতে এররটি কলারের কাছে ফেরত দেওয়া সাধারণ মান, তাই স্ট্যাক কিছুই খোলে না আর আপনার কোডের পাশ কাটিয়ে কিছু ছোঁড়া হয় না। কম্পাইলার আপনাকে এটি দেখতে বাধ্য করে।

## মূল বিষয়

`!T` ফেরত দেওয়া ফাংশন হয় মান নয়তো এরর দেয়:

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

`or` ব্লক ব্যর্থতায় চলে। এখানে ব্যর্থতার শাখা প্রিন্ট করে রিটার্ন করে, তাই সফল পথ `n` সরাসরি ব্যবহার করতে পারে।

## এরর মান

`or` ব্লকের ভিতরে ব্যর্থতা পাওয়া যায় `err` হিসেবে, একটি `IError` যার একটি বার্তা আর একটি সংখ্যাসূচক কোড আছে:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` কোড 0 সহ এরর তৈরি করে; `error_with_code` দুটোই সেট করে। স্ট্যান্ডার্ড লাইব্রেরি থেকে আসা এররেরও প্রায়ই কোড থাকে - অনুপস্থিত ফাইলের `os` এররের কোড 2।

একটি বাস্তবসম্মত ব্যর্থতার পথ, পার্সার যে বার্তা উৎপন্ন করেছিল তার সাথে:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## ব্যর্থতা সামলানো

`or` ব্লক ফলব্যাক মান উৎপন্ন করতে পারে:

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

এটি ফাংশন ছাড়তেও পারে: `or { return err }` ব্যর্থতা অপরিবর্তিত এগিয়ে দেয়, আর `or { panic(err) }` বাতিল করে।

`if` guard সফল হলে unwrap করে, আর তার `else` শাখায় `err` থাকে:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## প্রোপাগেট করা

কলের পরে `!` এররটি আপনার কলারের কাছে ফেরত পাঠায়:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` একই কাজ স্পষ্টভাবে করে, আর মাঝখানে কিছু কোড চালাতে হলে এটিই idiom:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## আরও গভীরে

**Result কোনো মান বহন করতে পারে না।** শুধু `!` মানে "ব্যর্থ হতে পারে, সফল হলে কিছুই না" - ভ্যালিডেশন বা লেখার আকৃতি:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**Result কয়েকটি মান বহন করতে পারে।** `!(int, int)` হল জোড়া বা এরর, আর `or` জোড়া দেয়:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` result ফেরত দিতে পারে না।** `fn main() !` কম্পাইল এরর: `main` মান ফেরত দিতে পারে না। `main`-এর ভিতরেই ব্যর্থতা সামলান।

**`?` আর `!` বিনিময়যোগ্য নয়।** result কলে `?` ব্যবহার ডিপ্রিকেটেড - কম্পাইলার বলে "propagating a Result like an Option is deprecated, use `r(n)!`"। option কলে `!` ব্যবহার কম্পাইল এরর ("to propagate a Result, the call must also return a Result type")।

**Channel বন্ধ হওয়ার সময় ব্যর্থতা জানাতে পারে।** `ch.close(error('...'))` চ্যানেলে একটি এরর রাখে; বাফার খালি হলে পড়ার সময় `or` ব্লকটি সেই এরর `err` হিসেবে চালায়:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| `f` যখন `!T` ফেরত দেয় তখন `x := f()` | কম্পাইল এরর: কলে `or` ব্লক বা `!` লাগে | `or { ... }` বা `!` যোগ করুন |
| স্টেটমেন্ট হিসেবে result ফেলে দেওয়া | ওয়ার্নিং: এতে `or` ব্লক বা `!` থাকা উচিত | সামলান |
| Result-এ `r()?` | ডিপ্রিকেশন এরর | `r()!` |
| Option-এ `o()!` | কম্পাইল এরর: কলে Result ফেরত দিতে হবে | `o()?` বা `or` |
| `fn main() !` | কম্পাইল এরর: `main` মান ফেরত দিতে পারে না | `main`-এ এরর সামলান |
| `or`/`else`-এর বাইরে `err` ব্যবহার | নাম অনির্ধারিত | কোডটি ব্লকে সরান |
| `!T` কলে মানহীন `or` ব্লক | কম্পাইল এরর: ব্লককে `T` দিতে হবে | মান ফেরত দিন, বা `return`/`panic` |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `!T` | একটি `T` বা একটি `IError` |
| `!` | ব্যর্থ হতে পারে, সফল মান নেই |
| `error('message')` | কোড 0 সহ এরর |
| `error_with_code('message', code)` | কোডসহ এরর |
| `x or { fallback }` | Unwrap, বা ফলব্যাক ব্যবহার |
| `x or { return err }` | Unwrap, বা প্রোপাগেট |
| `x or { panic(err) }` | Unwrap, বা বাতিল |
| `x!` | এরর প্রোপাগেট (কলার `!T` ফেরত দেয়) |
| `if x := f() { } else { }` | Unwrap; `else`-এ `err` পাওয়া যায় |
| `err.msg()`, `err.code()` | এররের বার্তা আর কোড |
| `!(A, B)` | কয়েকটি মানসহ result |

## অনুশীলনী

1. `safe_div(a int, b int) !int` লিখুন যা `b == 0` হলে
   `error('division by zero')` দেয়। একবার ডিফল্ট দিয়ে আর একবার `return err`
   দিয়ে সামলান।
2. একটি `!(int, int)` ফাংশন লিখুন আর `or` ব্লকে তা ভেঙে নিন।
3. একটি চ্যানেল খুলুন, `error('stopped')` দিয়ে বন্ধ করুন, আর receive-এর `or`
   ব্লক থেকে বার্তাটি প্রিন্ট করুন।

## পরবর্তী

[কাস্টম এরর](ch09-03-custom-errors.md)
