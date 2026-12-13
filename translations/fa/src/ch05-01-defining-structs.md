# تعریف struct ها

یک struct مقادیر مرتبط را زیر یک نام گروه می‌کند. روش V برای ساختن نوع جدیدی است که داده حمل می‌کند، و همان شکلی است که بیشتر داده یک برنامه به خود می‌گیرد. این صفحه خود اعلان را پوشش می‌دهد: فیلدها، literal ها، پیش‌فرض‌ها، نحو به‌روزرسانی، و ویژگی‌هایی که نحوه ساخت یا چیدمان یک struct را تغییر می‌دهند.

## مبانی

یک اعلان فیلدها را به صورت `name type` فهرست می‌کند:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

یک literal می‌تواند موقعیتی هم باشد - مقادیر از ترتیب اعلان پیروی می‌کنند - و یک literal خالی هر فیلد حذف‌شده را با پیش‌فرضش پر می‌کند:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

literal های موقعیتی فشرده‌اند، اما وقتی فیلدی جابه‌جا یا درج شود بی‌صدا می‌شکنند. برای هر چیزی بیشتر از یک جفت، از فیلدهای نام‌دار استفاده کنید.

فیلدها به‌طور پیش‌فرض غیرقابل تغییرند، حتی از طریق متغیر `mut`. برای تخصیص به یک فیلد، خود فیلد باید زیر `mut:` اعلان شده باشد (یا با `mut` درخطی)، و متغیر هم باید `mut` باشد:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## مقادیر پیش‌فرض

پیش‌فرض یک فیلد در اعلان نوشته می‌شود و هر وقت literal آن فیلد را تنظیم نکند اعمال می‌شود:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

بدون پیش‌فرض، یک فیلد مقدار صفر نوعش را می‌گیرد: `0`، `false`، `''`، `[]int{}` و غیره. به همین دلیل `Point{}` کامپایل می‌شود حتی با اینکه هیچ فیلدی را نام نمی‌برد.

## فیلدهای الزامی

`@[required]` آن راحتی را حذف می‌کند: فیلد باید در هر literal تنظیم شود.

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## literal های تودرتو

فیلدی که نوعش struct دیگری است با literal دیگری پر می‌شود. نام فیلد داخلی در چپ نوشته می‌شود و مقدار در راست:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` نام فیلدهای یک literal را هم‌تراز می‌کند، به همین دلیل مثال‌ها دونقطه‌ها را در یک ستون نشان می‌دهند.

## نحو به‌روزرسانی struct

`...u` هر فیلد `u` را در literal جدید کپی می‌کند، سپس فیلدهایی که بعد از آن فهرست می‌شوند آنچه را می‌خواهید تغییر دهید بازنویسی می‌کنند:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

این جانشین V برای آرگومان‌های اختیاری سازنده است: struct مبدأ فیلدهای خسته‌کننده را تأمین می‌کند و محل فراخوانی فقط آنچه تغییر می‌کند را نام می‌برد.

## آرگومان‌های struct انتهایی

structی که `@[params]` دارد می‌تواند به صورت literal انتهایی پاس داده شود که نام و آکولادهایش حذف می‌شوند:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

بدون `@[params]`، فراخوانی آخر دست‌کم یک فیلد لازم داشت: `make_button(text: '')`. این‌طور V آرگومان‌های نام‌دار و اختیاری را بدون افزودن آن‌ها به زبان به دست می‌آورد.

## literal های مرجع و struct های بینام

`&T{...}` یک مقدار struct می‌سازد و مرجعی به آن برمی‌گرداند؛ دسترسی به فیلد یکسان به نظر می‌رسد:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

یک struct وقتی یک بار استفاده می‌شود نیازی به نام ندارد، مثلاً به عنوان پارامتر یا نوع فیلد:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

برای شکل‌های یک‌بارمصرف راحت‌اند؛ وقتی شکل دوباره استفاده شد، به آن نام بدهید.

## چاپ و مقایسه

`println` یک struct را فیلد به فیلد چاپ می‌کند، و دو struct از یک نوع با `==` مقایسه می‌شوند:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

structی که متد `str()` دارد از طریق آن چاپ می‌شود - به [متدها](ch05-02-methods.md) مراجعه کنید.

## عمیق‌تر

### تخصیص struct فیلدها را کپی می‌کند، نه داده پشت آن‌ها را

struct ها انواع مقداری هستند: `b := a` هر فیلد را کپی می‌کند. برای فیلدهای مقیاسی این یک کپی کامل است، اما فیلدهای آرایه، نقشه و رشته هدرهایی هستند که به داده مشترک اشاره می‌کنند، بنابراین کپی همان بافر را مستعار می‌کند:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` همان `1` می‌ماند، اما `h.items` هم تغییر می‌کند. وقتی کپی باید مستقل باشد فیلد آرایه را کلون کنید: `h2.items = h.items.clone()`.

### چیدمان و ویژگی‌ها

فیلدهای struct برای هم‌ترازی پدینگ می‌گیرند، که معمولاً همان چیزی است که می‌خواهید و گاهی همان چیزی که وقتی struct به C عبور می‌کند باید از آن پرهیز کنید:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` پدینگ را حذف می‌کند (اینجا 5 بایت به جای 8). آن را برای قالب‌های دودویی و همکاری با C استفاده کنید، جایی که چیدمان بخشی از قرارداد است.

یک فیلد یک‌بایتی `u8` نوشته می‌شود: `byte` در V کنونی یک نوع نیست، بنابراین `b byte` با خطای نوع ناشناخته شکست می‌خورد.

نام فیلد می‌تواند یک کلمه کلیدی مثل `type` باشد - در موقعیت فیلد پذیرفته می‌شود:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

`@[noinit]` روی یک struct هر literal را از بیرون ماژولش مسدود می‌کند، بنابراین تنها راه گرفتن یک مقدار تابع سازنده است. کتابخانه این‌طور یک ناوردا را هنگام ساخت اعمال می‌کند:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `p.x = 5` روی فیلدی که `x int` اعلان شده | `` field `x` of struct `Point` is immutable `` | فیلد را زیر `mut:` و متغیر را `mut` اعلان کنید |
| نبودن فیلدی که `@[required]` دارد | `` field `Request.id` must be initialized `` | آن را در literal تنظیم کنید |
| literal موقعیتی پس از جابه‌جایی فیلدها | مقادیر در فیلدهای اشتباه می‌نشینند، یا خطای نوع | از فیلدهای نام‌دار استفاده کنید |
| انتظار اینکه کپی struct آرایه‌ها را عمیق کپی کند | هر دو کپی بافر آرایه را شریک‌اند | فیلد را صریح کلون کنید |
| فراخوانی تابع `@[params]` بدون هیچ فیلدی | فقط با `@[params]` کار می‌کند؛ وگرنه `` expected 1 argument, but got 0 `` | ویژگی را اضافه کنید یا یک فیلد بدهید |
| فرض اینکه `@[packed]` رایگان است | چیدمان دقیقاً اندازه فیلدهاست، بدون پدینگ هم‌ترازی | فقط برای داده حساس به چیدمان استفاده کنید |

## مرجع

| شکل | معنی |
|---|---|
| `T{field: value}` | literal نام‌دار |
| `T{value1, value2}` | literal موقعیتی، به ترتیب اعلان |
| `T{}` | هر فیلد روی پیش‌فرض یا مقدار صفرش |
| `&T{...}` | مرجعی به یک مقدار struct؛ عبارت نوع `&T` دارد |
| `...other` | کپی هر فیلد `other`، سپس بازنویسی |
| `@[required]` | فیلد باید در هر literal تنظیم شود |
| `@[params]` | آرگومان struct انتهایی می‌تواند حذف شود |
| `@[noinit]` | هیچ literal ای بیرون ماژول اعلان‌کننده مجاز نیست |
| `@[packed]` | بدون پدینگ بین فیلدها |
| `struct { ... }` | نوع struct بینام |

## تمرین‌ها

1. یک مستطیل با `width` و `height` مدل کنید، به آن پیش‌فرض `1` بدهید و دو نمونه که در یک فیلد تفاوت دارند چاپ کنید.
2. `fn birthday(u User) User` را با نحو به‌روزرسانی بنویسید، سپس کاربر قدیمی و جدید را چاپ کنید.
3. یک فیلد را `@[required]` علامت بزنید، تأیید کنید literal خالی شکست می‌خورد، سپس یک literal معتبر بسازید.

## بعدی

[متدها](ch05-02-methods.md)
