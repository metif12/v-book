# سیستم ماژول

یک برنامه V مجموعه‌ای از ماژول‌هاست. ماژول یک پوشه از فایل‌های `.v` است که یک فضای نام مشترک دارند: هر اعلانی در آن پوشه هر اعلان دیگر را می‌بیند، فارغ از اینکه در کدام فایل زندگی می‌کند. ایمپورت‌ها ماژول‌ها را به هم متصل می‌کنند، و نام ماژول همان چیزی است که پیش از نقطه می‌نویسید.

این طراحی دلیل خوانا ماندن یک پروژه V در حین رشد است. کد را بر اساس مسئولیت به پوشه‌ها تقسیم می‌کنید، هر پوشه یک فضای نام می‌گیرد، و یک فایل فقط از طریق `import` صریح می‌تواند به پوشه دیگری برسد.

## مبانی

### یک برنامه یک ماژول است

هر فایل `.v` به یک ماژول تعلق دارد. نقطه ورود `fn main()` در ماژول `main` است، و فایلی بدون اعلان ماژول بخشی از `main` است:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

نوشتن صریح اعلان هم مجاز است و وقتی فایل به‌وضوح نقطه ورود نیست مفید است:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### ایمپورت یک ماژول

`import` ماژول دیگری را به فایل می‌آورد. سپس اعلان‌های عمومی‌اش را از طریق نام ماژول فراخوانی می‌کنید:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

ایمپورت به ازای فایل است، نه به ازای پروژه. فایل دیگری در همان ماژول اگر بخواهد از `math` استفاده کند باید `import` خودش را بنویسد.

### ماژول خودتان

یک ماژول فقط یک پوشه کنار کد شماست:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` ماژول را اعلان می‌کند و آنچه بیرون می‌تواند استفاده کند را با `pub` علامت می‌زند:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` فایل دومی در همان ماژول است. فضای نام را شریک است، بنابراین `add` و `secret` را بدون ایمپورت چیزی فراخوانی می‌کند:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` پوشه را با نام ماژولش ایمپورت می‌کند:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### اجرای یک پروژه

دو دستور متفاوت وجود دارد و تفاوتشان مهم است:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` دستور پروژه است. اگر `main.v` تابع کمکی‌ای که در `util.v` است را صدا بزند، فقط `v run .` آن را می‌بیند؛ `v run main.v` گزارش می‌دهد `unknown function: helper`. هنگام توسعه یک برنامه چندفایلی از `v run .` استفاده کنید.

### ایمپورت‌های انتخابی و نام‌های مستعار

ایمپورت کامل تنها شکل نیست. آکولادها نام‌های مشخصی را به محدوده می‌آورند و `as` ماژول را تغییر نام می‌دهد:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

ایمپورت انتخابی هنوز یک ایمپورت ماژول است - کامپایلر بررسی می‌کند هر نامی که فهرست می‌کنید وجود دارد و عمومی است.

### زیرماژول‌ها

پوشه‌ای داخل پوشه یک ماژول، زیرماژول است. نام ماژولش همان نام پوشه خودش است و مسیر ایمپورت آن‌ها را با نقطه به هم می‌چسباند:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

مسیر ایمپورت `shapes.circle` است، اما نامی که صدا می‌زنید آخرین بخش است: `circle.area`، نه `shapes.circle.area`.

### v.mod

`v.mod` ریشه یک پروژه را علامت می‌زند و آن را توصیف می‌کند:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

یک ساخت ساده به آن نیاز ندارد - `v run .` پوشه‌ای بدون آن را هم کامپایل می‌کند - اما VPM، `v link` و حل وابستگی‌ها آن را می‌خوانند، بنابراین هر پروژه‌ای که به اشتراک گذاشته یا نصب شود باید آن را داشته باشد. فهرست `dependencies` همان چیزی است که `v install` بدون آرگومان نصب می‌کند.

### مقداردهی اولیه ماژول

یک ماژول می‌تواند `fn init()` را اعلان کند. وقتی ماژول ایمپورت می‌شود یک بار، پیش از `main`، اجرا می‌شود:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

`init` را کوچک نگه دارید. به عنوان عارضه جانبی یک ایمپورت اجرا می‌شود، که آن را جای بدی برای کاری می‌کند که فراخوان انتظارش را ندارد.

## عمیق‌تر

- **یک فضای نام به ازای هر ماژول.** همه فایل‌های یک پوشه آن را شریک‌اند. ترتیب فایل‌ها مهم نیست و تابع کمکی خصوصی در `calc.v` از `extra.v` قابل فراخوانی است.
- **نام ماژول باید با نام پوشه مطابق باشد.** پوشه `calc` که فایلش `module maths` می‌گوید با `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` شکست می‌خورد.
- **مسیر جستجو** پوشه پروژه، `vlib` (کتابخانه استاندارد) و پوشه‌های ماژول سراسری (VMODULES) است. به همین دلیل `import math` کتابخانه استاندارد را پیدا می‌کند در حالی که `import calc` پوشه شما را پیدا می‌کند.
- **ثابت‌های مکان در زمان کامپایل.** `@MOD` نام ماژول جاری است و `@FILE` مسیر فایل جاری:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  در یک ماژول کتابخانه‌ای `@MOD` نام آن ماژول را چاپ می‌کند؛ در یک برنامه `main` را چاپ می‌کند.
- **مستندات از قابلیت مشاهده پیروی می‌کند.** `v doc calc` API عمومی ماژول را چاپ می‌کند - ثابت‌ها، توابع، انواع و متدهایی که `pub` هستند - که آن را راهی سریع برای مرور اینکه یک ماژول واقعاً چه چیزی را در معرض می‌گذارد می‌کند.
- **نام کتابخانه استاندارد را دوباره استفاده نکنید.** ماژول محلی به نام `math` در سطح C با `vlib/math` تعارض پیدا می‌کند (`conflicting types for 'math__abs'`). یک نام مخصوص پروژه انتخاب کنید.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `module maths` در پوشه‌ای به نام `calc` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | نام ماژول را برابر نام پوشه کنید |
| `v run main.v` در حالی که تابع کمکی در `util.v` است | `unknown function: helper` | از `v run .` استفاده کنید |
| ایمپورت ماژول و هرگز استفاده نکردن از آن | هشدار: `module 'os' is imported but never used` | ایمپورت را حذف کنید، یا بنویسید `import os as _` |
| نام‌گذاری ماژول به نام یکی از ماژول‌های کتابخانه استاندارد | تعارض نوع در سطح C هنگام ساخت | یک نام ماژول یکتا انتخاب کنید |
| فراخوانی `shapes.circle.area()` برای `import shapes.circle` | `unknown function` روی `shapes` | `circle.area()` را صدا بزنید |
| فراموش کردن `pub` روی تابعی که ایمپورت می‌کنید | `function ... is private` | اعلان را `pub` علامت بزنید |

## مرجع

| شکل | معنی |
|---|---|
| `module name` | اعلان ماژول این فایل (اختیاری برای `main`) |
| `import m` | ایمپورت ماژول `m`، فراخوانی به صورت `m.fn()` |
| `import m { a, b }` | ایمپورت ماژول `m`، آوردن `a` و `b` به محدوده |
| `import m as x` | ایمپورت ماژول `m`، فراخوانی به صورت `x.fn()` |
| `import parent.child` | ایمپورت زیرماژول، فراخوانی به صورت `child.fn()` |
| `pub fn f()` | صدور یک تابع به ماژول‌های دیگر |
| `pub const c = 1` | صدور یک ثابت |
| `pub struct S {}` | صدور یک نوع |
| `fn init()` | یک بار اجرا هنگام ایمپورت ماژول |
| `@MOD` / `@FILE` | نام ماژول جاری / مسیر فایل |
| `v run .` | ساخت و اجرای ماژول main در پوشه جاری |
| `v run file.v` | ساخت و اجرای یک فایل |
| `v doc m` | چاپ API عمومی ماژول `m` |

## تمرین‌ها

1. یک ماژول `greet` با `pub fn hello(name string) string` بسازید، آن را از `main.v` ایمپورت کنید و پروژه را با `v run .` اجرا کنید.
2. یک برنامه را به دو فایل در همان ماژول تقسیم کنید: یک تابع کمکی خصوصی در `util.v` که `main.v` استفاده می‌کند. تأیید کنید `v run main.v` شکست می‌خورد و `v run .` موفق می‌شود.
3. زیرماژول `shapes/circle` را اضافه کنید و آن را به صورت `shapes.circle` ایمپورت کنید. توضیح دهید چرا فراخوانی `circle.area(2)` است و نه `shapes.circle.area(2)`.

## بعدی

[قابلیت مشاهده](ch07-02-visibility.md)
