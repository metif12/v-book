# حسب منشا خرابیاں

V کی خرابی کی ٹائپ انٹرفیس `IError` ہے: جس چیز میں `msg() string` اور
`code() int` ہو، وہ خرابی ہے۔ کوئی لائبریری ایسی منظم خرابی واپس کر سکتی ہے جو جملے کے بجائے
ڈیٹا رکھتی ہو، اور کالر پیغام سے موازنہ کیے بغیر طے کر سکتا ہے کہ کسی مخصوص
ناکامی کا کیا مطلب ہے۔

## بنیادی باتیں

جو بھی ٹائپ دونوں میتھڈز implement کرے، وہ خرابی ہے:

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

جو فنکشن ناکام ہو سکتا ہے وہ رزلٹ واپس کرتا ہے: بغیر کامیابی قدر والے رزلٹ کے لیے `!`،
یا ایسے رزلٹ کے لیے `!T` جو ایک اٹھائے۔

## خرابی کا ڈیٹا پڑھنا

حسب منشا خرابی ایک عام struct قدر ہے جو `!` فنکشن سے واپس آتی ہے۔ چونکہ
یہ struct ہے، کالر ٹائپ جانچ کے بعد اس کی فیلڈز پڑھ سکتا ہے:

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

`err is RangeError` متحرک ٹائپ جانچتا ہے اور شاخ کے اندر `err` کو اسی میں کھول دیتا ہے۔

## خرابی کی ٹائپ پر matching

`match`، `is` کا کئی راستوں والا ورژن ہے:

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

سم ٹائپ پر `match` کے برعکس، کمپائلر ہر وہ خرابی ٹائپ نہیں جانتا جو
فنکشن واپس کر سکتا ہے — `err` ایک `IError` انٹرفیس ہے۔ `else` کے بغیر `match`
غیر مطابقت پذیر خرابی کے لیے خاموشی سے کچھ نہیں کرتا، اس لیے ہمیشہ `else` لکھیں:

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

صرف `after match` پرنٹ ہوتا ہے: `BError` کسی شاخ سے مطابقت نہ رکھ سکی اور کوئی خرابی
رپورٹ نہ ہوئی۔

## حسب منشا خرابی آگے بھیجنا

`or { return err }` خرابی کو بغیر بدلے، بشمول اس کی ٹائپ، آگے بھیجتا ہے:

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

## گہرا جائزہ

**`code()` لازمی ہے۔** صرف `msg()` والا struct خرابی نہیں۔ اسے
`IError` میں کاسٹ کرنے پر درست پیغام ملتا ہے — "`M` doesn't implement method `code` of
interface `IError`" — جبکہ `!T` فنکشن سے واپس کرنے پر صرف اتنا کہا جاتا ہے کہ یہ
رزلٹ ٹائپ کے طور پر استعمال نہیں ہو سکتا۔ خالی `Error` struct ایمبیڈ کرنا
0 والا `code()` مہیا کر دیتا ہے:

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

**`str()`، `msg()` نہیں ہے۔** `IError.str()` پیغام واپس کرتا ہے اور جب کوڈ
مثبت ہو تو اسے بھی جوڑ دیتا ہے:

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

**`error()` ایک `MessageError` واپس کرتا ہے، خالی `Error` نہیں۔**
`error('plain')` کا کوڈ 0 ہے، اور اس کے لیے `err is Error` غلط ہے:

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

**خرابی enum اٹھا سکتی ہے۔** کوڈ کسی فیلڈ سے اخذ کیا جا سکتا ہے، جو
عددی کوڈ اور منظم ڈیٹا کو ہم آہنگ رکھتا ہے:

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

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| صرف `msg()` والا struct | کمپائل خرابی: یہ `code()` implement نہیں کرتا | `code()` شامل کریں، یا `Error` ایمبیڈ کریں |
| `else` کے بغیر `match err` | غیر مطابقت پذیر خرابیاں خاموشی سے نظر انداز ہوتی ہیں | ہمیشہ `else` شامل کریں |
| `err` کو ٹھوس ٹائپ سمجھنا | یہ ایک `IError` ہے | `err is T` یا `match` استعمال کریں |
| ڈیٹا کو `error('...')` میں ہموار کر دینا | ساخت ختم ہو جاتی ہے | struct واپس کریں |
| یہ توقع کہ `str()`، `msg()` کے برابر ہوگا | `str()` کوڈ جوڑتا ہے | `msg()` استعمال کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `IError` | خرابی کا انٹرفیس: `msg() string`، `code() int` |
| `error('message')` | کوڈ 0 والا `MessageError` |
| `error_with_code('message', code)` | کوڈ والا `MessageError` |
| `err.msg()`، `err.code()`، `err.str()` | خرابی کا پیغام، کوڈ، اور ڈسپلے شکل |
| `err is T` | ٹائپ جانچ؛ شاخ کے اندر `err` ایک `T` ہے |
| `match err { T { } else { } }` | خرابی کی ٹائپ پر ڈسپیچ |
| `struct E { Error }` | ڈیفالٹ `code()` ورثے میں لینا |

## مشقیں

1. ایسی `ConfigError` لکھیں جو غائب کنفگ فائل کا راستہ رکھے، اور اسے
   `load_config(path string) !` فنکشن سے واپس کریں۔
2. `fn safe_div(a int, b int) ?int` اور دو کال سائٹس لکھیں: ایک جو
   آگے بڑھائے، ایک جو ڈیفالٹ لگا دے۔
3. ایک `!string` فنکشن کو `?string` میں بدلیں اور نوٹ کریں کہ ہر کال سائٹ پر کیا بدلتا ہے۔
