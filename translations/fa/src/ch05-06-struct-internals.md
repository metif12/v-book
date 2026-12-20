# درون structها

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

## Next

[فصل ۶: enum ها و انواع جمع](ch06-enums-and-sum-types.md)
