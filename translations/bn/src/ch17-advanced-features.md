# অধ্যায় 17: অ্যাডভান্সড ফিচার

V-এর বেশিরভাগই সাধারণ কোড: মান, ফাংশন, কন্ট্রোল ফ্লো। এই অধ্যায় তার উপরের স্তর নিয়ে - ভাষার সেই অংশ যা প্রোগ্রাম এখনো কম্পাইল হওয়ার সময় চলে। Attribute কম্পাইলারকে ঘোষণা সম্পর্কে কিছু বলে, `$if` আর `$for` ঠিক করে প্রোগ্রামে কী থাকবে, আর অপারেটর ওভারলোডিং ও কম্পাইল-টাইম reflection একটি টাইপকে নিজেকে বর্ণনা করতে দেয়। ঠিকভাবে ব্যবহার করলে এরা পুনরাবৃত্তি দূর করে আর রান টাইমে কিছুই খরচ করে না।

## মূল বিষয়

### Attribute

Attribute হল `@[...]`-এ লেখা কম্পাইলারের নির্দেশ, ঘোষণার ঠিক আগে। এটি শুধু সেই ঘোষণায় প্রযোজ্য, আর `;` দিয়ে কয়েকটি জোড়া লাগানো যায়।

`@[deprecated]` কোনো আইটেমকে পুরনো চিহ্নিত করে। যেখানেই এখনো ব্যবহার হয় সেখানে কম্পাইলার ওয়ার্নিং দেয়, আর আর্গুমেন্ট কারণ যোগ করে:

```v
@[deprecated]
fn old_add(a int, b int) int {
    return a + b
}

@[deprecated: 'Use old_multiply instead']
fn old_multiply(a int, b int) int {
    return a * b
}

fn main() {
    println(old_add(1, 2))
    println(old_multiply(3, 4))
}
```
```output
3
12
```

ওয়ার্নিংগুলো stderr-এ কম্পাইল-টাইম বার্তা - প্রোগ্রাম তবুও চলে।

`@[inline]` C কম্পাইলারকে ছোট ফাংশন তার কল-জায়গায় পেস্ট করতে বলে, কলের overhead সরিয়ে বড় বাইনারির বিনিময়ে:

```v
@[inline]
fn square(x int) int {
    return x * x
}

fn main() {
    println(square(5))
}
```
```output
25
```

`@[unsafe]` ফাংশনকে বিপজ্জনক কাজ করা হিসেবে চিহ্নিত করে। `unsafe` ব্লকের ভিতরে না কল করলে কলারদের সতর্ক করা হয়:

```v
@[unsafe]
fn read_pointer(ptr voidptr) int {
    return unsafe { *(&int(ptr)) }
}

fn main() {
    x := 42
    println(unsafe { read_pointer(&x) })
}
```
```output
42
```

### কম্পাইল-টাইম শর্ত: `$if`

`$if` হল এমন `if` যা কম্পাইলার মূল্যায়ন করে সরিয়ে দেয়। যে শাখা মিথ্যা তা একেবারেই কম্পাইল হয় না, তাই সেখানে এমন কোডও থাকতে পারে যা শুধু অন্য প্ল্যাটফর্মে বিদ্যমান।

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` হল `v -g`-এর সেট করা ফ্ল্যাগ। `custom ?` আপনার নিজের ফ্ল্যাগ: `?` মানে "`-d custom` দেওয়া হয়েছিল কি?", তাই `v -d custom run main.v` সেই শাখা উল্টে দেয়। একই রূপ বিল্ট-ইন ফ্ল্যাগেও কাজ করে - `$if windows`, `$if x64`, `$if prealloc`, `$if ownership` - আর সম্পূর্ণ তালিকা রেফারেন্স অংশে।

### কম্পাইল-টাইম লুপ: `$for`

`$for` তার বডি প্রতিবার খোলে কম্পাইলারের জানা কোনো সোর্সের প্রতিটি আইটেমের জন্য। দৈনন্দিন দুই সোর্স হল কম্পাইল-টাইম স্ট্রিংয়ের সেগমেন্ট আর enum-এর মান:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    $for segment in 'users/:id/posts'.split('/') {
        $if !segment.starts_with(':') {
            println(segment)
        }
    }
    $for c in Color.values {
        println(c.name)
    }
}
```
```output
users
posts
red
green
blue
```

প্রতিটি ইটারেশন জেনারেট হওয়া কোড: `segment` নিজের স্কোপে স্ট্রিং লিটারাল, আর প্রতিটির জন্য `$if` আলাদাভাবে ঠিক হয়।

## আরও গভীরে

### জেনেরিক কোডে `$if`

জেনেরিক ফাংশনের ভিতরে টাইপ প্যারামিটার `T` কম্পাইল টাইমে জানা, তাই `$if T is ...` একটি ফাংশনকে প্রতি টাইপে আলাদা বডি দিতে দেয় - কোনো interface নেই, কোনো রান-টাইম টাইপ চেক নেই:

```v
fn describe[T](value T) string {
    $if T is int {
        return 'int: ${value}'
    } $else $if T is string {
        return 'string: ${value}'
    } $else {
        return 'other: ${value}'
    }
}

fn main() {
    println(describe(42))
    println(describe('hi'))
    println(describe(1.5))
}
```
```output
int: 42
string: hi
other: 1.5
```

### `$d` দিয়ে `-d` মান পড়া

`-d` ফ্ল্যাগ একটি মান বহন করতে পারে, আর `$d('name', default)` তা কম্পাইল টাইমে পড়ে। টাইপ ডিফল্ট অনুসরণ করে:

```v
fn main() {
    level := $d('level', 1)
    println('level = ${level}')
}
```
```output
level = 1
```

`v -d level=3 run main.v` প্রিন্ট করে `level = 3`; ফ্ল্যাগ ছাড়া ডিফল্ট ব্যবহৃত হয়।

### বিল্ডের উপর নির্ভর করা attribute

`@[if condition]` শর্ত সত্য হলে তবেই ঘোষণা কম্পাইল করে, এভাবেই debug-only helper ডিবাগ বিল্ডে থাকে আর রিলিজ বিল্ডে মিলিয়ে যায়:

```v
@[if debug]
fn log_debug(msg string) {
    println('debug: ${msg}')
}

fn main() {
    $if debug {
        log_debug('starting')
    }
    println('done')
}
```
```output
done
```

শুধু রিটার্ন মানহীন ফাংশন `@[if]` বহন করতে পারে, কারণ কলার এমন মান ব্যবহার করতে পারে না যা হয়তো নেই।

### কম্পাইল-টাইম reflection

প্রতিটি struct মেটাডেটা বহন করে যা কম্পাইলার পড়তে পারে: ফিল্ডের নাম ও টাইপ, আর তাদের উপর লেখা attribute। `$for field in T.fields` সেই মেটাডেটা হাঁটে, আর `$if field.typ is ...` তা সংকুচিত করে।

```v
struct User {
    id    int    @[json: 'userId'; required]
    name  string
    email string
}

fn main() {
    u := User{id: 1, name: 'Alice', email: 'alice@example.com'}
    $for field in User.fields {
        $if field.typ is string {
            value := u.$(field.name)
            println('${field.name} = ${value}')
        }
        for attr in field.attrs {
            println('  ${field.name} attr: ${attr}')
        }
    }
}
```
```output
id attr: json: 'userId'
  id attr: required
name = Alice
email = alice@example.com
```

`u.$(field.name)` হল কম্পাইল-টাইম নাম দিয়ে ফিল্ড অ্যাক্সেস। এটি শুধু স্ট্রিং ইন্টারপোলেশনের বাইরে কাজ করে - আগে লোকালে অ্যাসাইন করুন।

একই যন্ত্রণা প্রতিটি ফিল্ডের জন্য একবার ভ্যালিডেশন কোড লেখে:

```v
struct Config {
    host    string
    port    int
    timeout f64
}

fn validate_config(c Config) ! {
    $for field in Config.fields {
        $if field.typ is string {
            if c.$(field.name).len == 0 {
                return error('${field.name} must not be empty')
            }
        } $else $if field.typ is int {
            if c.$(field.name) <= 0 {
                return error('${field.name} must be positive')
            }
        }
    }
}

fn main() {
    cfg := Config{
        host: 'localhost'
        port: 8080
        timeout: 30.0
    }
    validate_config(cfg) or {
        println('Config invalid: ${err}')
        return
    }
    println('Config is valid')
}
```
```output
Config is valid
```

লুপটি কম্পাইল টাইমে মিলিয়ে যায়: তৈরি প্রোগ্রামে তিনটি ফিল্ডের জন্য খোলা চেকগুলো থাকে, আর রানটাইমে মেটাডেটা দেখে এমন কিছু থাকে না।

sum type একইভাবে তার ভ্যারিয়েন্ট প্রকাশ করে:

```v
type Value = int | string

fn main() {
    $for v in Value.variants {
        $if v.typ is int {
            println('int variant')
        } $else {
            println('string variant')
        }
    }
}
```
```output
int variant
string variant
```

মেথডও reflected হতে পারে। `$method()` সেই মেথড কল করে যা লুপ এখন দেখছে:

```v
struct Calc {}

fn (c Calc) double(n int) int {
    return n * 2
}

fn (c Calc) triple(n int) int {
    return n * 3
}

fn main() {
    c := Calc{}
    $for m in Calc.methods {
        $if m.return_type is int {
            result := c.$method(5)
            println('${m.name}: ${result}')
        }
    }
}
```
```output
double: 10
triple: 15
```

### অপারেটর ওভারলোডিং

V ইচ্ছাকৃতভাবে অপারেটর ওভারলোডিং নিয়ে রক্ষণশীল, কিন্তু ব্যবহারকারী-সংজ্ঞায়িত টাইপে অল্প কিছু অপারেটরের জন্য অনুমোদন করে। অপারেটর হল এমন মেথড যার নামই অপারেটর:

```v
struct Vec2 {
    x int
    y int
}

fn (a Vec2) + (b Vec2) Vec2 {
    return Vec2{x: a.x + b.x, y: a.y + b.y}
}

fn (a Vec2) - (b Vec2) Vec2 {
    return Vec2{x: a.x - b.x, y: a.y - b.y}
}

fn (a Vec2) * (b Vec2) Vec2 {
    return Vec2{x: a.x * b.x, y: a.y * b.y}
}

fn (a Vec2) str() string {
    return '(${a.x}, ${a.y})'
}

fn main() {
    a := Vec2{x: 10, y: 20}
    b := Vec2{x: 2, y: 4}
    println(a + b)
    println(a - b)
    println(a * b)
    mut c := a
    c += b
    println(c)
}
```
```output
(12, 24)
(8, 16)
(20, 80)
(12, 24)
```

`+` সংজ্ঞায়িত করলে `+=`-ও তৈরি হয়, আর `==` ও `<` সংজ্ঞায়িত করলে `!=`, `>`, `<=` আর `>=` তৈরি হয় - এজন্যই ওই চারটি নিজে লেখা যায় না:

```v
struct Version {
    major int
    minor int
}

fn (a Version) == (b Version) bool {
    return a.major == b.major && a.minor == b.minor
}

fn (a Version) < (b Version) bool {
    if a.major != b.major {
        return a.major < b.major
    }
    return a.minor < b.minor
}

fn main() {
    a := Version{major: 1, minor: 2}
    b := Version{major: 2, minor: 0}
    println(a == b)
    println(a != b)
    println(a < b)
    println(a > b)
    println(a <= b)
    println(a >= b)
}
```
```output
false
true
true
false
true
false
```

ইনডেক্সিং `[]` দিয়ে ওভারলোড হয়, আর ইনডেক্স দিয়ে অ্যাসাইনমেন্ট `[]=` দিয়ে:

```v
struct Grid {
mut:
    data [][]int
}

fn (g Grid) [] (row int) []int {
    return g.data[row]
}

fn (mut g Grid) []= (row int, value []int) {
    g.data[row] = value
}

fn main() {
    mut g := Grid{
        data: [[1, 2, 3], [4, 5, 6]]
    }
    println(g[1])
    g[0] = [7, 8, 9]
    println(g[0])
}
```
```output
[4, 5, 6]
[7, 8, 9]
```

## সাধারণ ভুল

| ভুল | যা হয় | সমাধান |
|---|---|---|
| মান ফেরত দেওয়া ফাংশনে `@[if debug]` | কম্পাইল এরর: only functions that do NOT return values can have `@[if debug]` tags | প্যারামিটার দিয়ে ফেরত দিন, বা `$if` বডিতে সরান |
| `$for x in some_array` | বডি নিঃশব্দে কখনো চলে না - `$for` রান-টাইম লুপ নয় | অ্যারের জন্য সাধারণ `for` ব্যবহার করুন |
| `println('${u.$(field.name)}')` | Parse error: unexpected token `${`, expecting name | লোকালে পড়ুন: `value := u.$(field.name)` |
| `>` বা `!=` সংজ্ঞায়িত করা | কম্পাইল এরর: they are auto generated from `==` and `<` | বদলে `==` আর `<` সংজ্ঞায়িত করুন |
| `unsafe`-এর বাইরে `@[unsafe]` ফাংশন কল | ওয়ার্নিং: must be called from an `unsafe` block | কলটি `unsafe { }`-এ মোড়ান |
| `$if sizeof(int) == 1` | কম্পাইল এরর: cannot evaluate the condition at compile time | রান-টাইম `if` ব্যবহার করুন, বা সমর্থিত `$if`-এ `$compile_error` |

## রেফারেন্স

### Attribute

| Attribute | প্রভাব |
|---|---|
| `@[deprecated]` | ঘোষণা যেখানে ব্যবহার হয় সেখানে ওয়ার্নিং |
| `@[deprecated: 'reason']` | একই, ওয়ার্নিংয়ে কারণসহ |
| `@[inline]` / `@[noinline]` | C কম্পাইলারকে ফাংশন inline করতে (বা না করতে) বলে |
| `@[unsafe]` | ফাংশন unsafe চিহ্নিত করে; `unsafe`-এর বাইরে কলারদের সতর্ক করা হয় |
| `@[if flag]` | `flag` সত্য হলে তবেই ঘোষণা কম্পাইল করে; ফাংশনকে কিছু ফেরত দিতে হবে না |
| `@[direct_array_access]` | ফাংশনে প্রোগ্রামারের অ্যারে ইনডেক্স বিশ্বাস করে, বাউন্ড চেক বাদ দেয় |
| `@[heap]` | struct সবসময় হিপে রাখে ([অধ্যায় 18](ch18-memory-management.md) দেখুন) |
| `@[packed]` | প্যাডিং ছাড়া struct ফিল্ড প্যাক করে ([অধ্যায় 18](ch18-memory-management.md) দেখুন) |

### কম্পাইল-টাইম রূপ

| রূপ | অর্থ |
|---|---|
| `$if cond { } $else { }` | শুধু মেলা শাখা কম্পাইল করে |
| `$if flag ? { }` | `-d flag`-এর উপর শাখা |
| `$if cond { a } $else { b }` | একই, এক্সপ্রেশন হিসেবে |
| `$for field in T.fields` | struct ফিল্ডের উপর খোলে |
| `$for e in T.values` | enum মানের উপর খোলে |
| `$for v in T.variants` | sum type ভ্যারিয়েন্টের উপর খোলে |
| `$for m in T.methods` | মেথডের উপর খোলে |
| `$for a in T.attributes` | ঘোষণার attribute-এর উপর খোলে |
| `$for part in 'a/b'.split('/')` | কম্পাইল-টাইম স্ট্রিং split-এর উপর খোলে |
| `$d('name', default)` | `-d name=value`-এর মান পড়ে |
| `$(field.name)` | reflected নাম দিয়ে ফিল্ড অ্যাক্সেস |
| `$method(args)` | reflected নাম দিয়ে মেথড কল |
| `$embed_file(path)` | কম্পাইল টাইমে ফাইল এক্সিকিউটেবলে এমবেড করে |
| `$compile_error('msg')` / `$compile_warn('msg')` | কম্পাইলেশন থামায় / সতর্ক করে |

### `$if` শর্ত

| শর্ত | সত্য যখন |
|---|---|
| `windows`, `linux`, `macos` | সেই OS-এর জন্য বিল্ড |
| `x64` | 64-বিট টার্গেটের বিল্ড |
| `debug` | `-g` দিয়ে বিল্ড |
| `test` | `v test` দিয়ে বিল্ড |
| `prealloc` | `-prealloc` দিয়ে বিল্ড |
| `autofree` | `-autofree` দিয়ে বিল্ড |
| `ownership` | `-ownership` দিয়ে বিল্ড |
| `gcboehm` | Boehm কালেক্টর ব্যবহার |
| `vgc` | V-এর নিজের কালেক্টর ব্যবহার |
| `myflag ?` | `-d myflag` দিয়ে বিল্ড |

### যে অপারেটর ওভারলোড করা যায়

| অপারেটর | মেথড রূপ | নোট |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | যৌগিক অ্যাসাইনমেন্ট তৈরি হয় |
| `< ==` | `fn (a T) < (b T) bool` | `> <= >=` আর `!=` তৈরি করে |
| `[]` | `fn (a T) [] (i int) E` | ইনডেক্স পড়া |
| `[]=` | `fn (mut a T) []= (i int, v E)` | ইনডেক্স লেখা |

## অনুশীলনী

1. একটি ফাংশনের চারপাশে `@[deprecated: 'use area2']` র্যাপার লিখুন, কল করুন, আর ওয়ার্নিং পড়ুন।
2. `fn sum[T](values []T) T` লিখুন যা `$if T is int { ... } $else $if T is f64 { ... }` দিয়ে শুধু সংখ্যাসূচক `T`-এর জন্য কম্পাইল হয়।
3. `$for field in Config.fields` দিয়ে খালি স্ট্রিং প্রত্যাখ্যান করা `validate` মেথড যোগ করুন, আর একটি ফিল্ডে `@[json: 'name']` attribute দিন যা লুপ প্রিন্ট করে।

## পরবর্তী

[অধ্যায় 18: মেমোরি ম্যানেজমেন্ট](ch18-memory-management.md)
