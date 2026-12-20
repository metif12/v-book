# কম্পাইল-টাইম লুপ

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
## কম্পাইল-টাইম reflection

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

