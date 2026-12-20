# تطبیق الگو

`match` شاخه‌بندی چندراهی V است. یک مقدار را با فهرستی از الگوها مقایسه می‌کند، اولین شاخه‌ای که جور باشد را اجرا می‌کند و - برخلاف `switch` در بسیاری از زبان‌ها - یک عبارت است، بنابراین کل ساختار می‌تواند مقداری تولید کند. روی اعداد، رشته‌ها، rune ها، enum ها، option ها و انواع جمع کار می‌کند، که آن را همراه طبیعی [فصل ۶](ch06-enums-and-sum-types.md) می‌کند.

## مبانی

هر شاخه یک الگو و سپس یک بلوک است. `else` آنچه را هیچ الگویی جور نکرده می‌گیرد:

```v
fn grade(n int) string {
    return match n {
        0, 1, 2 { 'low' }
        3...5 { 'mid' }
        6...100 { 'high' }
        else { 'other' }
    }
}

fn main() {
    for n in [0, 4, 6, 101] {
        println('${n}: ${grade(n)}')
    }
}
```
```output
0: low
4: mid
6: high
101: other
```

ویرگول چند مقدار را برای یک شاخه فهرست می‌کند، و `a...b` یک بازه فراگیر است: `3...5` با `3`، `4` و `5` جور می‌شود. شاخه `else` مقادیری را می‌گیرد که الگوها پوشش نمی‌دهند - بدون آن، یک `int` بدون تطبیق بی‌صدا مقدار صفر تولید می‌کند.

همان شکل روی رشته‌ها کار می‌کند و آخرین عبارت شاخه جور شده مقدار کل `match` است:

```v
fn shell(os_name string) string {
    return match os_name {
        'windows' { 'PowerShell' }
        'linux' { 'bash' }
        else { 'unknown' }
    }
}

fn main() {
    println(shell('windows'))
    println(shell('linux'))
    println(shell('plan9'))
}
```
```output
PowerShell
bash
unknown
```

## تطبیق روی شرط‌ها

تطبیق روی `true`، `match` را به زنجیره `if - else if - else` تبدیل می‌کند:

```v
fn size(n int) string {
    return match true {
        n > 10 { 'big' }
        n > 3 { 'medium' }
        else { 'small' }
    }
}

fn main() {
    println(size(20))
    println(size(5))
    println(size(1))
}
```
```output
big
medium
small
```

این روش اصطلاحی نوشتن شاخه‌های گارددار است - یک شرط برای هر شاخه، به ترتیب اولویت.

## enum ها

برای یک enum، `.variant` کوتاه‌نوشت `Enum.variant` است و شاخه‌ها مثل یک ماشین حالت خوانده می‌شوند:

```v
enum Direction {
    north
    south
    east
    west
}

fn turn(d Direction) string {
    return match d {
        .north { 'turning north' }
        .south { 'turning south' }
        .east { 'turning east' }
        .west { 'turning west' }
    }
}

fn main() {
    println(turn(.north))
    println(turn(.west))
}
```
```output
turning north
turning west
```

## انواع جمع

تطبیق روی یک نوع جمع، انواع واریانت را نام می‌برد. داخل یک شاخه مقدار به آن نوع باریک می‌شود:

```v
type Shape = Circle | Rect

struct Circle {
    radius f64
}

struct Rect {
    w f64
    h f64
}

fn area(s Shape) f64 {
    return match s {
        Circle {
            c := s
            3.14 * c.radius * c.radius
        }
        Rect { s.w * s.h }
    }
}

fn main() {
    println(area(Circle{radius: 2.0}))
    println(area(Rect{w: 2.0, h: 3.0}))
}
```
```output
12.56
6.0
```

اینجا `else` وجود ندارد و کامپایلر اعمال می‌کند که هر واریانت پوشش داده شود: شاخه گمشده خطاست و `else` غیرضروری هم خطاست.

## option ها

یک مقدار اختیاری روی `none` تطبیق می‌شود؛ هر چیز دیگر به `else` می‌رود:

```v
fn maybe(n int) ?int {
    if n > 0 {
        return n
    }
    return none
}

fn main() {
    o := maybe(3)
    match o {
        none { println('none') }
        else { println('some value') }
    }
    if v := maybe(5) {
        println('unwrapped ${v}')
    } else {
        println('none')
    }
}
```
```output
some value
unwrapped 5
```

داخل شاخه `else`، `o` هنوز یک `?int` است - برای استفاده از مقدار، با `if v := o { ... }` یا `or` بازش کنید.

## عمیق‌تر

### بازه‌ها فراگیرند و سه نقطه دارند

`1...5` با `1` تا `5` جور می‌شود. شکل انحصاری `1..5` رد می‌شود:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

بازه‌ها روی `int` و `rune` (و ثابت‌های آن انواع) کار می‌کنند:

```v
fn classify(c rune) string {
    return match c {
        `a`...`z` { 'lower' }
        `A`...`Z` { 'upper' }
        `0`...`9` { 'digit' }
        else { 'other' }
    }
}

fn main() {
    for c in [`q`, `Q`, `5`, `!`] {
        println('${c} ${classify(c)}')
    }
}
```
```output
q lower
Q upper
5 digit
! other
```

### match های enum بررسی نمی‌شوند، match های نوع جمع می‌شوند

یک `match` روی enum حتی وقتی واریانتی گم شده باشد کامپایل می‌شود. اگر آن واریانت در زمان اجرا ظاهر شود، عبارت نتیجه‌ای تعریف‌نشده تولید می‌کند - در یک اجرا رشته خالی، در اجرای دیگر یک کرش. همیشه هر واریانت را فهرست کنید یا `else` اضافه کنید.

یک `match` روی نوع جمع در زمان کامپایل بررسی می‌شود، بنابراین عادت ایمن از enum ها آنجا لازم نیست - و `else` وقتی همه چیز پوشش داده شده ممنوع است.

### آرایه‌ها بر اساس محتوا تطبیق می‌شوند

یک الگو می‌تواند آرایه باشد و عنصر به عنصر مقایسه می‌کند:

```v
fn main() {
    a := [1, 2]
    b := [1, 2]
    match a {
        b { println('same contents') }
        else { println('different') }
    }
    match [1, 2] {
        [1, 3] { println('wrong') }
        [1, 2] { println('right') }
        else { println('else') }
    }
}
```
```output
same contents
right
```

### چه چیزی نمی‌تواند الگو باشد

- struct literal ها: `Point{x: 1, y: 2}` در یک شاخه match خطای نحوی است.
  به جای آن یک فیلد را تطبیق دهید، یا از `if` استفاده کنید.
- مقداری داخل یک option: `match o { 5 { ... } }` با
  `` match expression with Option type only checks against `none` `` رد می‌شود. اول بازش کنید.
- شاخه‌های `ok` / `err` برای result ها: V چنین الگوهایی ندارد. یک `!T` را
  با `or { ... }` یا `!` مدیریت کنید.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| `1..5` در یک شاخه | `` match only supports inclusive (`...`) ranges `` | بنویسید `1...5` |
| واریانت enum گمشده بدون `else` | کامپایل می‌شود؛ نتیجه تعریف‌نشده در زمان اجرا | هر واریانت را پوشش دهید یا `else` اضافه کنید |
| واریانت نوع جمع گمشده | `` match must be exhaustive `` | شاخه را اضافه کنید |
| `else` روی match کامل نوع جمع | `` match expression is exhaustive, `else` is unnecessary `` | `else` را حذف کنید |
| تطبیق یک option با یک مقدار | `` only checks against `none` `` | با `if v := o` بازش کنید |
| `ok` / `err` در یک match | `` undefined ident: `ok` `` | از `or { ... }` یا `!` استفاده کنید |
| `Point{x: 1}` به عنوان الگو | `` invalid expression: unexpected token `{` `` | `p.x` را تطبیق دهید، یا از `if` استفاده کنید |

## مرجع

| الگو | با چه چیزی جور می‌شود |
|---|---|
| `5` | یک مقدار دقیق |
| `1, 2` | هر یک از چند مقدار |
| `1...5` | یک بازه فراگیر |
| `'text'` | یک رشته |
| `.variant` | یک واریانت enum |
| `Type { ... }` | یک واریانت نوع جمع، باریک‌شده |
| `none` | یک option خالی |
| `else` | هر چیز دیگری |
| `match true { cond { ... } }` | شرط‌های بولی |

## تمرین‌ها

1. `fn season(month int) string` را با بازه‌ها بنویسید، با `else` برای ماه‌های نامعتبر.
2. یک `?string` را تطبیق دهید: برای حالت خالی `none` چاپ کنید و در غیر این صورت مقدار را باز کنید.
3. `Shape` را با یک واریانت `Square` گسترش دهید و آن را هم در `area` و هم در یک `match` جدید بدون `else` مدیریت کنید.

## بعدی

[struct ها، enum ها و match](ch06-04-by-example-structs-and-enums.md)
