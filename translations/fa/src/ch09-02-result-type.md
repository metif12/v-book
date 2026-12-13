# نوع Result

یک result مقداری است که ممکن است شکستی حمل کند: `!T` یا یک `T` است یا یک خطا. برخلاف یک استثنا، خطا یک مقدار معمولی است که به فراخوان برگردانده می‌شود، بنابراین هیچ چیز پشته را باز نمی‌کند و هیچ چیز از کنار کد شما پرتاب نمی‌شود. کامپایلر وادارتان می‌کند به آن نگاه کنید.

## مبانی

تابعی که `!T` برمی‌گرداند یا مقدار برمی‌گرداند یا خطا:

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

بلوک `or` هنگام شکست اجرا می‌شود. اینجا شاخه شکست چاپ می‌کند و برمی‌گردد، بنابراین مسیر موفقیت می‌تواند مستقیم از `n` استفاده کند.

## مقدار خطا

داخل یک بلوک `or` شکست به صورت `err` در دسترس است، یک `IError` با یک پیام و یک کد عددی:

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

`error('message')` خطایی با کد 0 می‌سازد؛ `error_with_code` هر دو را تنظیم می‌کند. خطاهای آمده از کتابخانه استاندارد اغلب کد هم دارند - یک خطای `os` برای فایل گمشده کد 2 دارد.

یک مسیر شکست واقعی، با پیامی که تجزیه‌کننده تولید کرد:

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

## مدیریت یک شکست

بلوک `or` می‌تواند مقدار جایگزین را تولید کند:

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

همچنین می‌تواند تابع را ترک کند: `or { return err }` شکست را بدون تغییر می‌فرستد و `or { panic(err) }` متوقف می‌شود.

گارد `if` در موفقیت باز می‌کند و شاخه `else` آن `err` را دارد:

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

## انتشار

`!` بعد از یک فراخوانی خطا را به فراخوان شما برمی‌گرداند:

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

`or { return err }` همان کار را صریح انجام می‌دهد و اصطلاح است وقتی بین آن‌ها لازم است کدی اجرا کنید:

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

## عمیق‌تر

**یک result می‌تواند هیچ مقداری حمل نکند.** `!` تنها یعنی «ممکن است شکست بخورد، در موفقیت چیزی نیست» - شکل یک اعتبارسنجی یا یک نوشتن:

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

**یک result می‌تواند چند مقدار حمل کند.** `!(int, int)` یک جفت یا یک خطاست و `or` یک جفت می‌دهد:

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

**`main` نمی‌تواند result برگرداند.** `fn main() !` خطای کامپایل است: `main` نمی‌تواند مقدار برگرداند. شکست را داخل `main` مدیریت کنید.

**`?` و `!` قابل تعویض نیستند.** استفاده از `?` روی فراخوانی result منسوخ است - کامپایلر می‌گوید «propagating a Result like an Option is deprecated, use `r(n)!`». استفاده از `!` روی فراخوانی option خطای کامپایل است («to propagate a Result, the call must also return a Result type»).

**کانال‌ها می‌توانند شکست را هنگام بستن گزارش کنند.** `ch.close(error('...'))` خطایی در کانال ذخیره می‌کند؛ پس از تخلیه بافر، خواندن از آن بلوک `or` را با همان خطا در `err` اجرا می‌کند:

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

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `x := f()` وقتی `f` یک `!T` برمی‌گرداند | خطای کامپایل: فراخوانی باید بلوک `or` یا `!` داشته باشد | `or { ... }` یا `!` اضافه کنید |
| دور انداختن یک result به عنوان دستور | هشدار: باید بلوک `or` یا `!` داشته باشد | مدیریتش کنید |
| `r()?` روی یک Result | خطای منسوخ‌شدن | `r()!` |
| `o()!` روی یک Option | خطای کامپایل: فراخوانی باید Result برگرداند | `o()?` یا `or` |
| `fn main() !` | خطای کامپایل: `main` نمی‌تواند مقدار برگرداند | خطا را در `main` مدیریت کنید |
| استفاده از `err` بیرون `or`/`else` | نام تعریف‌نشده | کد را به داخل بلوک ببرید |
| بلوک `or` بدون مقدار برای فراخوانی `!T` | خطای کامپایل: بلوک باید یک `T` بدهد | مقدار برگردانید، یا `return`/`panic` |

## مرجع

| شکل | معنی |
|---|---|
| `!T` | یک `T` یا یک `IError` |
| `!` | ممکن است شکست بخورد، بدون مقدار موفقیت |
| `error('message')` | خطایی با کد 0 |
| `error_with_code('message', code)` | خطایی با یک کد |
| `x or { fallback }` | باز کردن، یا استفاده از جایگزین |
| `x or { return err }` | باز کردن، یا انتشار |
| `x or { panic(err) }` | باز کردن، یا توقف |
| `x!` | انتشار خطا (فراخوان `!T` برمی‌گرداند) |
| `if x := f() { } else { }` | باز کردن؛ `err` در `else` در دسترس است |
| `err.msg()`، `err.code()` | پیام و کد خطا |
| `!(A, B)` | resultی با چند مقدار |

## تمرین‌ها

1. `safe_div(a int, b int) !int` بنویسید که وقتی `b == 0` مقدار `error('division by zero')` برگرداند. یک بار با پیش‌فرض و یک بار با `return err` مدیریتش کنید.
2. یک تابع `!(int, int)` بنویسید و در یک بلوک `or` تجزیه‌اش کنید.
3. کانالی باز کنید، با `error('stopped')` ببندید و پیام را از بلوک `or` یک دریافت چاپ کنید.

## بعدی

[خطاهای سفارشی](ch09-03-custom-errors.md)
