# توابع

یک تابع قطعه‌ای نام‌دار از کار است: به آن یک نام بدهید، مقادیری که لازم دارد (پارامترها) و چیزی که برمی‌گرداند (نوع بازگشتی). V توابع ساده و متدها روی انواع دارد - این صفحه توابع ساده را پوشش می‌دهد؛ متدها در [struct ها](ch05-structs.md) هستند.

## تعریف و فراخوانی

```v
fn add(a int, b int) int {
    return a + b
}

fn main() {
    result := add(2, 3)
    println(result)
}
```
```output
5
```

امضای تابع را از چپ به راست بخوانید: `fn`، نام، پارامترها به صورت جفت‌های `name type`، سپس نوع بازگشتی. `main` خاص است: هیچ پارامتری نمی‌گیرد و چیزی برنمی‌گرداند.

## پارامترها غیرقابل تغییرند

مثل هر متغیر، پارامتر هم فقط‌خواندنی است مگر اینکه خلافش اعلان شود:

```v ignore
fn inc(x int) {
    x++ // error: `x` is immutable
}
```

`mut` فقط برای آرایه‌ها، interface ها، نقشه‌ها، اشاره‌گرها و struct ها مجاز است. برای یک عدد، به جای آن مقدار جدید را برگردانید:

```v
fn inc(x int) int {
    return x + 1
}

fn main() {
    n := 41
    println(inc(n))
}
```
```output
42
```

وقتی آرگومان یک struct یا آرایه است، `mut` به تابع اجازه می‌دهد مقدار فراخوان را تغییر دهد - این در [مالکیت و حافظه](ch04-ownership-and-memory.md) پوشش داده شده است.

## مقادیر بازگشتی

یک تابع می‌تواند هیچ، یک یا چند مقدار برگرداند:

```v
fn greet(name string) {
    println('Hello, ${name}!')
}

fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    greet('World')
    q, r := divmod(17, 5)
    println('quotient: ${q}, remainder: ${r}')
}
```
```output
Hello, World!
quotient: 3, remainder: 2
```

`(int, int)` یک چندتایی (tuple) از انواع بازگشتی است. در محل فراخوانی می‌توانید همه را باز کنید، یا یکی را با `_` دور بیندازید:

```v
fn divmod(a int, b int) (int, int) {
    return a / b, a % b
}

fn main() {
    q, _ := divmod(17, 5)
    println(q)
}
```
```output
3
```

`return` تابع را هم زودتر متوقف می‌کند، که اغلب از تودرتو شدن روشن‌تر است:

```v
fn sign(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n > 0 {
        return 'positive'
    }
    return 'zero'
}

fn main() {
    println(sign(-5))
    println(sign(0))
    println(sign(3))
}
```
```output
negative
zero
positive
```

## توابع variadic

پارامتری که `...T` نوشته می‌شود هر تعداد آرگومان از نوع `T` را می‌پذیرد و به صورت آرایه بسته‌بندی می‌شود:

```v
fn sum(nums ...int) int {
    mut total := 0
    for n in nums {
        total += n
    }
    return total
}

fn main() {
    println(sum(1, 2, 3))
    println(sum(10, 20))
}
```
```output
6
30
```

## توابع بالا برده می‌شوند

یک تابع می‌تواند پیش از خطی که آن را تعریف می‌کند فراخوانی شود:

```v
fn main() {
    println(add(2, 3))
}

fn add(a int, b int) int {
    return a + b
}
```
```output
5
```

## توابع به عنوان مقدار

نوع یک تابع به صورت `fn (int) int` نوشته می‌شود - پارامترها در پرانتز، سپس نوع بازگشتی. این توابع را مثل هر مقدار دیگری قابل پاس دادن می‌کند:

```v
fn apply(f fn (int) int, x int) int {
    return f(x)
}

fn double(x int) int {
    return x * 2
}

fn main() {
    println(apply(double, 21))
    square := fn (x int) int {
        return x * x
    }
    println(apply(square, 7))
}
```
```output
42
49
```

توابع بی‌نام که با `fn (...) { ... }` نوشته می‌شوند در [ویژگی‌های تابعی](ch13-functional-features.md) عمیق‌تر پوشش داده شده‌اند.

## بازگشت

یک تابع می‌تواند خودش را فراخوانی کند؛ حالت پایه آن را متوقف می‌کند:

```v
fn fact(n int) int {
    if n <= 1 {
        return 1
    }
    return n * fact(n - 1)
}

fn main() {
    println(fact(5))
}
```
```output
120
```

## توابعی که می‌توانند شکست بخورند

نوع بازگشتی `?T` یعنی «یک مقدار یا هیچ»، و `!T` یعنی «یک مقدار یا یک خطا». فراخوان باید شکست را پیش از استفاده از مقدار مدیریت کند:

```v ignore
fn parse_port(s string) !int {
    n := s.int()
    if n < 1 || n > 65535 {
        return error('not a port: ${s}')
    }
    return n
}
```

این موضوع [مدیریت خطا](ch09-error-handling.md) است.

## عمیق‌تر

- توابع مقدار پیش‌فرض پارامتر ندارند و V سربارگذاری (overloading) ندارد: هر نام یک بار تعریف می‌شود.
- هر چیزی که داخل یک تابع اعلان شود به آن محلی است؛ چیزی جز از طریق مقدار بازگشتی (یا یک آرگومان `mut`) بیرون نمی‌رود.
- `@[inline]` از کامپایلر می‌خواهد یک تابع کوچک را inline کند - یک راهنما برای مسیرهای داغ، که در [کارایی](ch22-performance-and-benchmarking.md) پوشش داده شده است.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `mut` روی پارامتر `int` | خطای کامپایل: آرگومان‌های قابل تغییر فقط برای آرایه‌ها، interface ها، نقشه‌ها، اشاره‌گرها، struct ها یا نام‌های مستعارشان مجازند | مقدار جدید را برگردانید |
| تغییر یک پارامتر | خطای کامپایل: غیرقابل تغییر است | آن را `mut` اعلان کنید (struct/آرایه) یا مقداری برگردانید |
| فراموش کردن نوع بازگشتی | تابع نمی‌تواند مقداری برگرداند | بعد از پارامترها `int`، `string`، ... را اضافه کنید |
| دو تابع با یک نام | خطای کامپایل | یکی را تغییر نام دهید |

## تمرین‌ها

1. `max(a int, b int) int` را بدون استفاده از تابع داخلی بنویسید.
2. `count_vowels(s string) int` را بنویسید، سپس آن را برای `'naïve'` چاپ کنید.
3. یک `fib(n int) int` بازگشتی بنویسید و `fib(10)` را با نسخه تکراری مقایسه کنید.

## بعدی

[کامنت‌ها](ch03-04-comments.md)
