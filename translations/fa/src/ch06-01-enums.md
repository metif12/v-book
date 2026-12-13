# enum ها

یک enum نوعی با مجموعه‌ای ثابت از مقادیر نام‌دار است. مجموعه‌ای از ثابت‌ها را به نوعی تبدیل می‌کند که کامپایلر می‌تواند بررسی کند، بنابراین تابعی که `Color` می‌گیرد نمی‌تواند یک روز هفته به آن داده شود. هر واریانت در زیر یک مقدار صحیح دارد، که enum ها را ارزان، قابل هش و آسان برای تبدیل می‌کند.

## اعلان یک enum

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

داخل یک شاخه `match`، `.up` یعنی `Direction.up` - نوع از مقدار در حال تطبیق از قبل معلوم است. این کوتاه‌نوشت در تخصیص‌ها هم وقتی نوع مقصد معلوم است کار می‌کند (`steps = .left`).

## مقادیر و تبدیل

به‌طور پیش‌فرض اولین واریانت `0` است و هر واریانت بعدی یکی بیشتر، بنابراین enum به `int` تبدیل می‌شود:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

پس از یک مقدار صریح، شماره‌گذاری از آن ادامه می‌یابد:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` برابر `0` است (یکی بعد از `-1`) و `d` برابر `11` (یکی بعد از `10`).

`E.from(n)` مسیر مخالف را می‌رود و یک result برمی‌گرداند، چون هر عدد صحیحی واریانت نیست:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

`from` برای عددی خارج از بازه با `invalid value` شکست می‌خورد.

## `str()` و نام‌های سفارشی

`str()` شناسه واریانت را به صورت رشته برمی‌گرداند و `println` از آن استفاده می‌کند:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

تعریف متد `str()` خودتان آن پیش‌فرض را جایگزین می‌کند:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## انواع صحیح پایه

به‌طور پیش‌فرض نوع پایه `int` است. `as` نوع باریک‌تری انتخاب می‌کند، که اندازه مقدار را کوچک می‌کند:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## enum های پرچمی

`@[flag]` واریانت‌ها را پرچم بیتی می‌کند - مقادیر `1`، `2`، `4`، ... - بنابراین با `|` ترکیب می‌شوند و با `&` یا `.has()` آزموده می‌شوند:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

پرچم‌ها برای مجموعه گزینه‌هایی که به صورت یک عدد صحیح سفر می‌کنند ایده‌آل‌اند.

## enum ها به عنوان کلید نقشه

enum ها قابل هش هستند، بنابراین کلید نقشه خوبی‌اند - جدولی از وضعیت‌ها، یا برچسبی برای هر گزینه:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## عمیق‌تر

### مقادیر باید یکتا باشند

دو واریانت با مقدار یکسان خطای کامپایل است:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

کامپایلر وقتی تکرار عمدی است `@[_allow_multiple_values]` را پیشنهاد می‌دهد - مثلاً نام‌های مستعار یک وضعیت - اما کم استفاده کنید، چون `str()` و `from()` فقط یکی از تکراری‌ها را نام می‌برند.

### فقط تساوی تعریف شده است

`==` و `!=` روی enum ها کار می‌کنند؛ ترتیب نه:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

وقتی به مقایسه یا حساب نیاز دارید با `int()` تبدیل کنید.

### تبدیل یک عدد صحیح به enum ناامن است

`E.from(n)` بررسی می‌شود؛ یک تبدیل خام نه، و V از شما می‌خواهد این را بگویید:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### match های enum از نظر کامل بودن بررسی نمی‌شوند

برخلاف match روی یک نوع جمع، یک match روی enum لازم نیست هر واریانت را پوشش دهد. اگر مقدار به هیچ شاخه‌ای نخورد، نتیجه تعریف‌نشده است - اغلب مقدار صفر، گاهی بدتر. همیشه هر واریانت را پوشش دهید یا `else` اضافه کنید.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| دو واریانت با مقدار یکسان | `` enum value `1` already exists `` | به هر کدام مقدار یکتا بدهید، یا با `@[_allow_multiple_values]` اجازه بگیرید |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)` را مقایسه کنید |
| `Color(2)` بدون `unsafe` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | از `Color.from(2)` استفاده کنید |
| `match` غیرکامل روی enum | کامپایل می‌شود؛ مقادیر بدون تطبیق نتیجه تعریف‌نشده تولید می‌کنند | هر واریانت را فهرست کنید یا `else` اضافه کنید |
| انتظار اینکه `str()` برچسب سفارشی برگرداند | مگر بازنویسی کنید، شناسه را برمی‌گرداند | `fn (e E) str() string` را تعریف کنید |

## مرجع

| شکل | معنی |
|---|---|
| `enum E { a b c }` | واریانت‌ها با مقادیر `0`، `1`، `2` |
| `enum E { a = 10 b }` | مقادیر صریح و ادامه‌یافته |
| `enum E as u8` | نوع صحیح پایه باریک‌تر |
| `@[flag] enum E` | پرچم‌های بیتی: `1`، `2`، `4`، ... |
| `E.a` / `.a` | واریانت مشخص‌شده / کوتاه‌نوشت |
| `int(e)` | عدد صحیح پایه |
| `e.str()` | نام واریانت، یا بازنویسی شما |
| `E.from(n)` | `!E` از یک عدد صحیح |
| `unsafe { E(n) }` | تبدیل بررسی‌نشده از عدد صحیح |

## تمرین‌ها

1. یک چراغ راهنمایی را به عنوان enum با متد `next()` که قرمز، سبز، زرد را می‌چرخاند مدل کنید.
2. یک enum برای روزهای هفته با متد `is_weekend() bool` بنویسید.
3. به enum `@[flag]` مجوزها مقادیر `read`، `write`، `exec` بدهید؛ دو تا را ترکیب و هر کدام را با `has()` بیازمایید.

## بعدی

[انواع جمع](ch06-02-sum-types.md)
