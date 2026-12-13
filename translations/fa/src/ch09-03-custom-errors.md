# خطاهای سفارشی

نوع خطای V همان interface `IError` است: هر چیزی با `msg() string` و `code() int` یک خطاست. یک کتابخانه می‌تواند خطای ساختاریافته‌ای برگرداند که به جای یک جمله داده حمل می‌کند، و فراخوان می‌تواند بدون تطبیق روی پیام تشخیص دهد یک شکست خاص چه معنایی دارد.

## مبانی

هر نوعی که هر دو متد را پیاده‌سازی کند یک خطاست:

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

تابعی که می‌تواند شکست بخورد result برمی‌گرداند: `!` برای result بدون مقدار موفقیت، یا `!T` برای resultی که یکی حمل می‌کند.

## خواندن داده خطا

خطای سفارشی یک مقدار struct معمولی است که از تابع `!` برگردانده می‌شود. چون struct است، فراخوان می‌تواند پس از بررسی نوع فیلدهایش را بخواند:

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

`err is RangeError` نوع پویا را بررسی و `err` را درون شاخه به آن باز می‌کند.

## تطبیق روی نوع خطا

`match` نسخه چندراهی `is` است:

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

برخلاف `match` روی نوع جمع، کامپایلر هر نوع خطایی که یک تابع می‌تواند برگرداند را نمی‌داند - `err` یک interface `IError` است. `match` بدون `else` برای خطای بدون تطبیق بی‌صدا هیچ کاری نمی‌کند، پس همیشه `else` را بنویسید:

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

فقط `after match` چاپ می‌شود: `BError` با هیچ بازویی جور نشد و هیچ خطایی گزارش نشد.

## انتشار یک خطای سفارشی

`or { return err }` خطا را بدون تغییر، همراه با نوعش، می‌فرستد:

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

## عمیق‌تر

**`code()` الزامی است.** structی با فقط `msg()` خطا نیست. تبدیل آن به `IError` پیام دقیقی می‌دهد - «`M` doesn't implement method `code` of interface `IError`» - در حالی که برگرداندن آن از تابع `!T` فقط می‌گوید نمی‌تواند به عنوان نوع result استفاده شود. تودرتو کردن struct خالی `Error` یک `code()` برابر 0 تأمین می‌کند:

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

**`str()` همان `msg()` نیست.** `IError.str()` پیام را برمی‌گرداند و وقتی کد مثبت است آن را ضمیمه می‌کند:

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

**`error()` یک `MessageError` برمی‌گرداند، نه `Error` خالی.**
`error('plain')` کد 0 دارد و `err is Error` برای آن نادرست است:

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

**یک خطا می‌تواند enum حمل کند.** کد می‌تواند از یک فیلد مشتق شود، که کد عددی و داده ساختاریافته را هم‌زمان نگه می‌دارد:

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

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| structی با فقط `msg()` | خطای کامپایل: `code()` را پیاده‌سازی نمی‌کند | `code()` اضافه کنید، یا `Error` را تودرتو کنید |
| `match err` بدون `else` | خطاهای بدون تطبیق بی‌صدا نادیده گرفته می‌شوند | همیشه `else` اضافه کنید |
| برخورد با `err` مثل یک نوع مشخص | یک `IError` است | از `err is T` یا `match` استفاده کنید |
| تخت کردن داده در `error('...')` | ساختار از دست می‌رود | struct را برگردانید |
| انتظار اینکه `str()` برابر `msg()` باشد | `str()` کد را ضمیمه می‌کند | از `msg()` استفاده کنید |

## مرجع

| شکل | معنی |
|---|---|
| `IError` | interface خطا: `msg() string`، `code() int` |
| `error('message')` | یک `MessageError` با کد 0 |
| `error_with_code('message', code)` | یک `MessageError` با یک کد |
| `err.msg()`، `err.code()`، `err.str()` | پیام، کد و شکل نمایش خطا |
| `err is T` | آزمون نوع؛ `err` داخل شاخه یک `T` است |
| `match err { T { } else { } }` | ارسال بر اساس نوع خطا |
| `struct E { Error }` | ارث‌بری یک `code()` پیش‌فرض |

## تمرین‌ها

1. یک `ConfigError` بنویسید که مسیر یک فایل پیکربندی گمشده را حمل کند، و آن را از تابع `load_config(path string) !` برگردانید.
2. `fn safe_div(a int, b int) ?int` و دو محل فراخوانی بنویسید: یکی که منتشر می‌کند، یکی که یک پیش‌فرض جایگزین می‌کند.
3. یک تابع `!string` را به `?string` تبدیل کنید و یادداشت کنید در هر محل فراخوانی چه تغییر می‌کند.
