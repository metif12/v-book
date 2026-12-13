# কাস্টম এরর

V-এর এরর টাইপ হল `IError` ইন্টারফেস: `msg() string` আর `code() int` থাকা যেকোনো কিছুই এরর। একটি লাইব্রেরি এক বাক্যের বদলে ডেটা বহন করা গঠনবদ্ধ এরর ফেরত দিতে পারে, আর কলার বার্তার সাথে মিলিয়ে না দেখেই ঠিক করতে পারে নির্দিষ্ট ব্যর্থতার অর্থ কী।

## মূল বিষয়

যেকোনো টাইপ যা দুটি মেথডই ইমপ্লিমেন্ট করে সেটিই এরর:

```v
struct ValidationError {
    field   string
    message string
}

fn (e ValidationError) msg() string {
    return 'invalid ${e.field}: ${e.message}'
}

fn (e ValidationError) code() int {
    return 100
}

fn validate_age(age int) ! {
    if age < 0 {
        return ValidationError{
            field:   'age'
            message: 'must not be negative'
        }
    }
}

fn main() {
    validate_age(-1) or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
100: invalid age: must not be negative
```

যে ফাংশন ফেল করতে পারে সে result ফেরত দেয়: সফল মানহীন result-এর জন্য `!`, বা মান বহনকারী result-এর জন্য `!T`।

## এররের ডেটা পড়া

কাস্টম এরর `!` ফাংশন থেকে ফেরত আসা সাধারণ struct মান। যেহেতু এটি struct, টাইপ চেকের পরে কলার তার ফিল্ড পড়তে পারে:

```v
struct RangeError {
    value int
    max   int
}

fn (e RangeError) msg() string {
    return '${e.value} is above ${e.max}'
}

fn (e RangeError) code() int {
    return 422
}

fn check(n int) !int {
    if n > 10 {
        return RangeError{
            value: n
            max:   10
        }
    }
    return n
}

fn main() {
    check(12) or {
        if err is RangeError {
            println('bad value: ${err.value}, max ${err.max}')
        }
    }
}
```
```output
bad value: 12, max 10
```

`err is RangeError` ডাইনামিক টাইপ যাচাই করে আর শাখার ভিতরে `err`-কে সেখানে unwrap করে।

## এরর টাইপের উপর match

`match` হল `is`-এর বহুমুখী সংস্করণ:

```v
struct NotFoundError {
    key string
}

fn (e NotFoundError) msg() string {
    return 'missing ${e.key}'
}

fn (e NotFoundError) code() int {
    return 300
}

struct LockedError {
    until i64
}

fn (e LockedError) msg() string {
    return 'locked until ${e.until}'
}

fn (e LockedError) code() int {
    return 301
}

fn lookup(k string) !string {
    if k == 'locked' {
        return LockedError{until: 5}
    }
    return NotFoundError{
        key: k
    }
}

fn main() {
    lookup('cache') or {
        match err {
            NotFoundError {
                println('missing ${err.key}')
            }
            LockedError {
                println('locked until ${err.until}')
            }
            else {
                println(err.msg())
            }
        }
    }
}
```
```output
missing cache
```

sum type-এর উপর `match`-এর বিপরীতে কম্পাইলার জানে না একটি ফাংশন কোন কোন এরর টাইপ ফেরত দিতে পারে - `err` হল `IError` ইন্টারফেস। `else` ছাড়া `match` না-মেলা এররের জন্য নিঃশব্দে কিছুই করে না, তাই সবসময় `else` লিখুন:

```v
struct AError {
    x int
}

fn (e AError) msg() string {
    return 'A'
}

fn (e AError) code() int {
    return 1
}

struct BError {
    y string
}

fn (e BError) msg() string {
    return 'B'
}

fn (e BError) code() int {
    return 2
}

fn make(n int) !int {
    if n == 0 {
        return AError{x: 1}
    }
    return BError{y: 'b'}
}

fn main() {
    make(1) or {
        match err {
            AError {
                println('A ${err.x}')
            }
        }
        println('after match')
    }
}
```
```output
after match
```

শুধু `after match` প্রিন্ট হয়: `BError` কোনো শাখায় মেলেনি আর কোনো এররও রিপোর্ট হয়নি।

## কাস্টম এরর প্রোপাগেট করা

`or { return err }` এররটি অপরিবর্তিত এগিয়ে দেয়, টাইপসহ:

```v
struct MenuError {
    missing string
}

fn (e MenuError) msg() string {
    return 'no such dish: ${e.missing}'
}

fn (e MenuError) code() int {
    return 200
}

fn order(dish string) !string {
    if dish == 'pizza' {
        return 'one pizza'
    }
    return MenuError{
        missing: dish
    }
}

fn order_for_table(table string, dish string) !string {
    ordered := order(dish) or { return err }
    return 'table ${table}: ${ordered}'
}

fn main() {
    ok := order_for_table('4', 'pizza') or { 'failed' }
    bad := order_for_table('4', 'soup') or { err.msg() }
    println('${ok} / ${bad}')
}
```
```output
table 4: one pizza / no such dish: soup
```

## আরও গভীরে

**`code()` বাধ্যতামূলক।** শুধু `msg()` থাকা struct এরর নয়। একে `IError`-এ কাস্ট করলে নির্দিষ্ট বার্তা দেয় - "`M` doesn't implement method `code` of interface `IError`" - অথচ `!T` ফাংশন থেকে ফেরত দিলে শুধু বলে এটি result টাইপ হিসেবে ব্যবহার করা যায় না। খালি `Error` struct এমবেড করলে 0 কোডের `code()` জোগানো হয়:

```v
struct ParseError {
    Error
    text string
}

fn (e ParseError) msg() string {
    return 'cannot parse "${e.text}"'
}

fn parse(s string) !int {
    if s == '' {
        return ParseError{text: s}
    }
    return s.int()
}

fn main() {
    parse('') or {
        println('${err.msg()} code=${err.code()}')
    }
}
```
```output
cannot parse "" code=0
```

**`str()` আর `msg()` এক নয়।** `IError.str()` বার্তা ফেরত দেয় আর কোড ধনাত্মক হলে তা জুড়ে দেয়:

```v
struct QuotaError {
    used int
}

fn (e QuotaError) msg() string {
    return 'quota exceeded'
}

fn (e QuotaError) code() int {
    return 429
}

fn upload() !int {
    return QuotaError{
        used: 10
    }
}

fn main() {
    upload() or {
        println('msg: ${err.msg()}')
        println('str: ${err.str()}')
    }
}
```
```output
msg: quota exceeded
str: quota exceeded; code: 429
```

**`error()` খালি `Error` নয়, `MessageError` ফেরত দেয়।** `error('plain')`-এর কোড 0, আর তার জন্য `err is Error` মিথ্যা:

```v
fn main() {
    e := error('plain')
    println(e.msg())
    println(e.code())
    println(e is Error)
}
```
```output
plain
0
false
```

**এরর একটি enum বহন করতে পারে।** কোড একটি ফিল্ড থেকে উদ্ভূত হতে পারে, যা সংখ্যার কোড আর গঠনবদ্ধ ডেটা সামঞ্জস্যপূর্ণ রাখে:

```v
enum Stage {
    parse
    validate
}

struct PipelineError {
    stage Stage
    text  string
}

fn (e PipelineError) msg() string {
    return '${e.stage}: ${e.text}'
}

fn (e PipelineError) code() int {
    return int(e.stage) + 1
}

fn run(s string) !int {
    if s == '' {
        return PipelineError{
            stage: .parse
            text:  'empty input'
        }
    }
    return 1
}

fn main() {
    run('') or {
        println('${err.code()}: ${err.msg()}')
        if err is PipelineError {
            println('stage=${err.stage}')
        }
    }
}
```
```output
1: parse: empty input
stage=parse
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| শুধু `msg()` থাকা struct | কম্পাইল এরর: এটি `code()` ইমপ্লিমেন্ট করে না | `code()` যোগ করুন, বা `Error` এমবেড করুন |
| `else` ছাড়া `match err` | না-মেলা এরর নিঃশব্দে উপেক্ষিত | সবসময় `else` যোগ করুন |
| `err`-কে কংক্রিট টাইপ ভাবা | এটি `IError` | `err is T` বা `match` ব্যবহার করুন |
| ডেটা `error('...')`-এ চ্যাপ্টা করা | গঠন হারিয়ে যায় | struct ফেরত দিন |
| `str()` `msg()`-এর সমান হবে ভাবা | `str()` কোড জুড়ে দেয় | `msg()` ব্যবহার করুন |

## রেফারেন্স

| রূপ | অর্থ |
|---|---|
| `IError` | এরর ইন্টারফেস: `msg() string`, `code() int` |
| `error('message')` | কোড 0 সহ একটি `MessageError` |
| `error_with_code('message', code)` | কোডসহ একটি `MessageError` |
| `err.msg()`, `err.code()`, `err.str()` | এররের বার্তা, কোড আর প্রদর্শন রূপ |
| `err is T` | টাইপ পরীক্ষা; শাখার ভিতরে `err` হল `T` |
| `match err { T { } else { } }` | এরর টাইপের উপর ডিসপ্যাচ |
| `struct E { Error }` | ডিফল্ট `code()` উত্তরাধিকারে পায় |

## অনুশীলনী

1. একটি `ConfigError` লিখুন যা অনুপস্থিত config ফাইলের পাথ বহন করে, আর তা
   `load_config(path string) !` ফাংশন থেকে ফেরত দিন।
2. `fn safe_div(a int, b int) ?int` আর দুটি কল-জায়গা লিখুন: একটি প্রোপাগেট
   করে, একটি ডিফল্ট বসায়।
3. একটি `!string` ফাংশনকে `?string`-এ বদলান আর প্রতিটি কল-জায়গায় কী বদলায়
   তা লক্ষ্য করুন।
