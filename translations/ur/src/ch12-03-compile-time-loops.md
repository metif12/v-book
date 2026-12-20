# کمپائل ٹائم لوپس

`$for` اپنے باڈی کو اس ذریعے کے ہر آئٹم کے لیے ایک ایک بار کھول دیتا ہے جو کمپائلر جانتا ہے۔ دو
روزمرہ ذرائع کمپائل ٹائم اسٹرنگ کے سیگمنٹس اور enum کی قدریں ہیں:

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

ہر تکرار پیدا شدہ کوڈ ہے: `segment` اپنے اسکوپ میں ایک اسٹرنگ لٹرل ہے، اور `$if` ہر ایک کے لیے الگ طے ہوتا ہے۔
## کمپائل ٹائم ریفلیکشن

ہر struct میٹا ڈیٹا رکھتا ہے جو کمپائلر پڑھ سکتا ہے: اس کی فیلڈز کے نام اور ٹائپس،
اور ان پر لکھے گئے ایٹریبیوٹس۔ `$for field in T.fields` اس میٹا ڈیٹا پر چلتا ہے، اور
`$if field.typ is ...` اسے تنگ کرتا ہے۔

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

`u.$(field.name)` کمپائل ٹائم نام سے فیلڈ رسائی ہے۔ یہ صرف اسٹرنگ انٹرپولیشن سے باہر
چلتی ہے - پہلے اسے کسی مقامی متغیر میں رکھیں۔

یہی مشینری ہر فیلڈ کے لیے ایک بار تصدیقی کوڈ لکھ دیتی ہے:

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

لوپ کمپائل ٹائم پر غائب ہو جاتا ہے: تیار پروگرام میں تین فیلڈز کے لیے کھلی ہوئی جانچیں ہوتی ہیں، اور رن ٹائم پر میٹا ڈیٹا دیکھنے والا کچھ نہیں۔

سم ٹائپس اسی طرح اپنے ویریئنٹس ظاہر کرتی ہیں:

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

میتھڈز پر بھی ریفلیکشن ہو سکتی ہے۔ `$method()` وہ میتھڈ بلاتا ہے جسے لوپ
اس وقت دیکھ رہا ہے:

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

