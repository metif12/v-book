# نوع Option

یک option مقداری است که ممکن است غایب باشد: `?T` یا یک `T` است یا `none`. V هیچ `null` ای ندارد، بنابراین «اینجا چیزی نیست» نوعی است که کامپایلر وادارتان می‌کند مدیریتش کنید. جستجوی نقشه‌ای که چیزی پیدا نمی‌کند یا جستجویی که به نتیجه نمی‌رسد یک option برمی‌گردانند.

## مبانی

تابعی که `?T` برمی‌گرداند یا مقدار برمی‌گرداند یا `none`:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { -1 })
    println(half(7) or { -1 })
    println(half(10))
}
```
```output
5
-1
Option(5)
```

بلوک `or` فقط وقتی نتیجه `none` است اجرا می‌شود و آخرین عبارت آن مقدار جایگزین است. چاپ مستقیم یک option پوششش را نشان می‌دهد: `Option(5)`.

## ساختن یک option

هر عبارتی را می‌توان با یک تبدیل به option تبدیل کرد، و چند عملیات استاندارد از قبل یکی برمی‌گردانند - مثلاً جستجوی نقشه:

```v
fn main() {
    a := ?int(42)
    b := ?int(none)
    println(a or { 0 })
    println(b or { 8080 })
    m := {
        'v': 1
    }
    println(m['v'] or { 0 })
    println(m['missing'] or { 0 })
}
```
```output
42
8080
1
0
```

فیلد یک struct هم می‌تواند اختیاری باشد، که روش بیان «تنظیم نشده» در یک پیکربندی است:

```v
struct Config {
mut:
    port ?int
}

fn main() {
    mut c := Config{}
    println(c.port or { 80 })
    c.port = 8080
    println(c.port or { 80 })
    c.port = none
    println(c.port or { 80 })
}
```
```output
80
8080
80
```

## باز کردن

چهار شکل بیشتر کد را پوشش می‌دهند. اولی یک پیش‌فرض است:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    println(half(10) or { 0 })
    println(half(8) or { panic('no half') })
}
```
```output
5
4
```

دومی تابع را ترک می‌کند - `or { return }` در `main`، `or { return none }` در تابع option دیگر:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn quarter(n int) ?int {
    h := half(n) or { return none }
    return h / 2
}

fn main() {
    println(quarter(8) or { -1 })
    println(quarter(7) or { -1 })
}
```
```output
2
-1
```

سومی گارد `if` است که فقط در شاخه موفقیت باز می‌کند:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    if x := half(10) {
        println('half is ${x}')
    } else {
        println('no half')
    }
    if x := half(7) {
        println('half is ${x}')
    } else {
        println('no half')
    }
}
```
```output
half is 5
no half
```

چهارمی `none` را با `?` به فراخوان منتشر می‌کند:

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

`?` فقط در تابعی مجاز است که خودش option برمی‌گرداند.

## عمیق‌تر

**`or` باید نوع مقدار را تولید کند، یا خارج شود.** `x or { none }` خطای کامپایل است: بلوک باید یک `int` بدهد، نه `none`. وقتی می‌خواهید منتشر کنید بنویسید `or { return none }`.

**Option بولی نیست.** `if x` که `x` یک `?int` است با «non-bool type `?int` used as if condition» شکست می‌خورد. از `if x != none`، یک گارد `if` یا `or` استفاده کنید.

**`if x != none` فقط داخل شاخه باز می‌کند.** بیرون، `x` دوباره option است:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    if x != none {
        println(x + 1)
    }
    println(x)
}
```
```output
6
Option(5)
```

خط اول `6` چاپ می‌کند؛ دوم `Option(5)`، چون بررسی متغیر را تغییر نداد.

**`match` هم باز نمی‌کند.** شاخه `none` کار می‌کند، اما شاخه `else` هنوز option را می‌گیرد:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    x := half(10)
    match x {
        none { println('none') }
        else { println('some ${x}') }
    }
}
```
```output
some Option(5)
```

`some Option(5)` چاپ می‌کند. وقتی مقدار بازشده را می‌خواهید `or` یا گارد `if` را ترجیح دهید.

**Option ها بر اساس مقدار مقایسه می‌شوند.** `==` و `!=` بین دو option از یک نوع و در برابر `none` کار می‌کنند:

```v
fn half(n int) ?int {
    if n % 2 != 0 {
        return none
    }
    return n / 2
}

fn main() {
    a := half(10)
    b := half(10)
    c := half(8)
    println(a == b)
    println(a == c)
    println(a == none)
}
```
```output
true
false
false
```

**`?` و `!` قابل تعویض نیستند.** `?` فقط یک option را منتشر می‌کند؛ روی فراخوانی result منسوخ است («propagating a Result like an Option is deprecated, use `r(n)!`»). `!` روی فراخوانی option خطای کامپایل است.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `x := f()` وقتی `f` یک `?T` برمی‌گرداند | خطای کامپایل: فراخوانی باید بلوک `or` یا `?` داشته باشد | `or { ... }` اضافه کنید یا منتشر کنید |
| `if x` که `x` یک `?int` است | خطای کامپایل: نوع غیر بولی | `if x != none` یا یک گارد `if` |
| `or { none }` | خطای کامپایل: بلوک باید یک `T` بدهد | `or { return none }` |
| `f()!` روی تابع option | خطای کامپایل: `!` Result ها را منتشر می‌کند | `f()?` یا `or` |
| `r()?` روی تابع result | خطای منسوخ‌شدن | `r()!` |
| استفاده از `x` به عنوان `int` پس از `if x != none` | هنوز option است | استفاده را داخل شاخه نگه دارید |
| فرض اینکه `else` در `match` باز می‌کند | هنوز option را نگه می‌دارد | از `or` یا یک گارد استفاده کنید |

## مرجع

| شکل | معنی |
|---|---|
| `?T` | یک `T` یا `none` |
| `none` | مقدار غایب |
| `?int(x)` | یک مقدار option صریح |
| `x or { fallback }` | باز کردن، یا استفاده از جایگزین |
| `x or { return none }` | باز کردن، یا انتشار |
| `x or { panic('message') }` | باز کردن، یا توقف |
| `x?` | انتشار `none` (فراخوان `?T` برمی‌گرداند) |
| `if x := f() { } else { }` | باز کردن در شاخه موفقیت |
| `if x != none { }` | بررسی، درون شاخه باز شده |
| `m[key]` | جستجوی نقشه، از قبل یک option |
| `x == y`، `x == none` | تساوی option |

## تمرین‌ها

1. `first_even(items []int) ?int` بنویسید که اولین عدد زوج را برگرداند، یا `none`. یک بار با پیش‌فرض و یک بار با انتشار `?` فراخوانی‌اش کنید.
2. به یک struct فیلد اختیاری بدهید. آن را با `or` بخوانید، `none` تخصیص دهید، دوباره بخوانید و دو خروجی را توضیح دهید.
3. یک تابع `?int` را از داخل تابعی `!int` صدا بزنید. خطا را بخوانید، سپس با بلوک `or`ی که خطا برمی‌گرداند اصلاحش کنید.

## بعدی

[نوع Result](ch09-02-result-type.md)
