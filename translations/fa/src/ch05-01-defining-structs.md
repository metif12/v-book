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

## بعدی

[متدها](ch05-02-methods.md)
