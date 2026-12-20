# فصل ۶: enum ها و انواع جمع

دو نوع برای «یکی از مجموعه‌ای ثابت از چیزها». یک enum یکی از مجموعه‌ای ثابت از ثابت‌های نام‌دار است - یک رنگ، یک وضعیت، یک جهت. یک نوع جمع یکی از مجموعه‌ای ثابت از *انواع* است - شکلی که یا دایره است یا مستطیل، مقداری که یا int است یا string. هر دو نوع‌دار بررسی می‌شوند و هر دو به‌طور طبیعی با `match`، ساختار تطبیق الگوی V، جفت می‌شوند.

## enum ها

یک enum مجموعه‌ای از واریانت‌ها را اعلان می‌کند. هر واریانت یک مقدار صحیح دارد و کامپایلر بررسی می‌کند که مقدارِ نوع enum یکی از آن‌ها باشد:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.blue
    println(c)
    println(int(c))
    match c {
        .red { println('warm') }
        .green { println('cool') }
        .blue { println('cool') }
    }
}
```
```output
blue
2
cool
```

داخل یک شاخه `match`، `.red` کوتاه‌نوشت `Color.red` است. enum ها می‌توانند مقادیر صریح حمل کنند (`ok = 200`)، از پایه صحیح باریک‌تری استفاده کنند (`enum Code as u8`)، با `@[flag]` پرچم بیتی باشند، و به `int` و از آن تبدیل شوند. همه این‌ها در [enum ها](ch06-01-enums.md) است.

## انواع جمع

یک نوع جمع اجتماع چند نوع موجود را نام می‌برد:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn main() {
    println(area(Circle{radius: 5.0}))
    println(area(Rectangle{width: 10.0, height: 20.0}))
}
```
```output
78.5
200.0
```

داخل شاخه `Circle`، کامپایلر می‌داند `s` یک `Circle` است، بنابراین `s.radius` مجاز است. همان باریک‌سازی نکته اصلی است: match هر واریانت را مدیریت می‌کند و هر شاخه نوع درست را می‌بیند. داستان کامل، از جمله بررسی‌های `is` و تبدیل‌های `as`، در [انواع جمع](ch06-02-sum-types.md) است.

## تطبیق الگو

`match` یک مقدار را با شاخه‌ها مقایسه می‌کند و اولین شاخه‌ای که جور باشد را اجرا می‌کند. همچنین یک عبارت است، پس می‌تواند مقداری تولید کند:

```v
fn describe(x ?int) string {
    if v := x {
        return 'value: ${v}'
    }
    return 'no value'
}

fn main() {
    println(describe(42))
    println(describe(none))
}
```
```output
value: 42
no value
```

`if v := x` یک optional را فقط وقتی مقدار دارد باز می‌کند - یکی از چند شکل الگو که در [تطبیق الگو](ch06-03-pattern-matching.md) پوشش داده شده‌اند.

## عمیق‌تر: کامل بودن یکسان نیست

یک match روی یک نوع جمع باید هر واریانت را پوشش دهد، وگرنه کامپایلر ردش می‌کند. یک match روی enum به همان شکل بررسی *نمی‌شود*: جا گذاشتن یک واریانت کامپایل می‌شود و مقدار بدون تطبیق به نتیجه‌ای تعریف‌نشده می‌افتد. همیشه همه واریانت‌های enum را فهرست کنید یا `else` اضافه کنید. این نامتقارنی آسان از چشم می‌افتد و ارزش یادآوری دارد؛ در [تطبیق الگو](ch06-03-pattern-matching.md) نشان داده شده است.

## در این فصل

| صفحه | چه چیزی را پوشش می‌دهد |
|---|---|
| [enum ها](ch06-01-enums.md) | واریانت‌ها، مقادیر، `from`، پرچم‌ها، انواع پایه |
| [انواع جمع](ch06-02-sum-types.md) | اجتماع انواع، `is`، `as`، متدها، کامل بودن |
| [تطبیق الگو](ch06-03-pattern-matching.md) | شکل‌های `match`، بازه‌ها، option ها، گاردها با `match true` |
| [struct ها، enum ها و match](ch06-04-by-example-structs-and-enums.md) | |

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `match` روی enum بدون `else` و با جا گذاشتن یک واریانت | کامپایل می‌شود؛ مقدار بدون تطبیق نتیجه‌ای تعریف‌نشده تولید می‌کند | همه واریانت‌ها را پوشش دهید یا `else` اضافه کنید |
| `match` روی نوع جمع بدون `else` و با جا گذاشتن یک واریانت | `` match must be exhaustive `` | شاخه را اضافه کنید، یا `else` |
| `s.radius` بیرون شاخه `Circle` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | اول با `match` یا `is` باریک کنید |
| تبدیل `Color(2)` از int | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | از `Color.from(2)` استفاده کنید |
| `match` روی option در برابر یک مقدار | `` only checks against none `` | اول باز کنید: `if v := x { ... }` |

## تمرین‌ها

1. یک چراغ راهنمایی را به عنوان enum با متد `next()` مدل کنید و روی آن match کنید.
2. `type Expr = int | string` را تعریف کنید و `describe(e Expr) string` بنویسید.
3. یک match روی enum بنویسید که یک واریانت را جا می‌گذارد، سپس `else` اضافه کنید و تفاوت را توضیح دهید.

## بعدی

[فصل ۷: ماژول‌ها و بسته‌ها](ch07-modules-and-packages.md)
