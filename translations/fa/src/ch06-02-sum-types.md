# انواع جمع

نوع جمع نوعی است که دقیقاً یکی از مجموعه‌ای ثابت از انواع دیگر را نگه می‌دارد. پاسخ V به «این مقدار یا دایره است یا مستطیل» بدون توسل به interface یا یک توده بی‌نوع است: کامپایلر هر واریانت ممکن را می‌داند و یک `match` می‌تواند هر کدام را با فیلدهای درست مدیریت کند.

## مبانی

یک نوع جمع را با `type Name = A | B | C` اعلان کنید:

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
    c := Circle{radius: 5.0}
    r := Rectangle{width: 10.0, height: 20.0}
    println(area(c))
    println(area(r))
}
```
```output
78.5
200.0
```

پاس دادن یک `Circle` جایی که `Shape` انتظار می‌رود به‌طور ضمنی تبدیل می‌شود. داخل شاخه `Circle` کامپایلر `s` را به `Circle` باریک می‌کند، بنابراین `s.radius` مجاز است. تبدیل می‌تواند صریح هم باشد: `Shape(c)`.

## `is` و `as`

`is` واریانت را می‌آزماید و داخل یک `if` نوع را باریک می‌کند:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn describe(s Shape) string {
    if s is Circle {
        return 'circle with radius ${s.radius}'
    }
    return 'rectangle'
}

fn main() {
    println(describe(Circle{radius: 2.0}))
    println(describe(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
circle with radius 2.0
rectangle
```

`as` وقتی که از قبل می‌دانید کدام واریانت است، یک مقدار جمع را به آن واریانت تبدیل می‌کند:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    s := Shape(Circle{radius: 2.0})
    if s is Circle {
        c := s as Circle
        println(c.radius)
    }
}
```
```output
2.0
```

تبدیل `as` روی واریانت اشتباه یک panic زمان اجراست، نه خطای کامپایل. panic می‌گوید `as cast: cannot cast main.Rectangle to main.Circle`. `match` یا یک بررسی `is` را ترجیح دهید.

## چند واریانت در یک شاخه

یک شاخه می‌تواند بیش از یک نوع را فهرست کند وقتی یکسان مدیریت می‌شوند:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn kind(s Shape) string {
    return match s {
        Circle, Rectangle { 'shape' }
    }
}

fn main() {
    println(kind(Circle{radius: 1.0}))
    println(kind(Rectangle{width: 1.0, height: 2.0}))
}
```
```output
shape
shape
```

شاخه به یک واریانت باریک نمی‌شود، بنابراین داخل آن نمی‌توانید فیلدهای مخصوص یک واریانت را بخوانید.

## متدها روی یک نوع جمع

متدها مثل هر نوع دیگری به نوع جمع متصل می‌شوند و هر کدام روی `self` تطبیق می‌کند:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn (s Shape) area() f64 {
    return match s {
        Circle { 3.14 * s.radius * s.radius }
        Rectangle { s.width * s.height }
    }
}

fn (s Shape) str() string {
    return match s {
        Circle { 'circle(${s.radius})' }
        Rectangle { 'rect(${s.width}x${s.height})' }
    }
}

fn main() {
    shapes := [Shape(Circle{radius: 1.0}), Shape(Rectangle{width: 2.0, height: 3.0})]
    for s in shapes {
        println('${s} area=${s.area()}')
    }
}
```
```output
circle(1.0) area=3.14
rect(2.0x3.0) area=6.0
```

## انواع اولیه و آرایه‌ها به عنوان واریانت

واریانت‌ها لازم نیست struct باشند - هر نوعی کار می‌کند، از جمله انواع اولیه، آرایه‌ها و مراجع:

```v
type Value = int | string | []int

fn show(v Value) string {
    return match v {
        int { 'int ${v}' }
        string { 'string ${v}' }
        []int { 'ints ${v}' }
    }
}

fn main() {
    println(show(1))
    println(show('hi'))
    println(show([1, 2]))
}
```
```output
int 1
string hi
ints [1, 2]
```

## عمیق‌تر

### match ها باید کامل باشند

هر واریانت نوع جمع باید در یک `match` ظاهر شود، وگرنه کامپایلر ردش می‌کند:

```v ignore
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width f64
}

fn area(s Shape) f64 {
    return match s {
        Circle { s.radius } // error: match must be exhaustive (add `Rectangle` or `else`)
    }
}
```

وقتی همه واریانت‌ها پوشش داده شوند، افزودن `else` خودش خطاست: کامپایلر می‌گوید match کامل است و `else` لازم نیست. `else` را فقط تا وقتی که یک واریانت واقعاً مدیریت‌نشده است استفاده کنید.

### تساوی و چاپ

مقادیر جمع با `==` و `!=` مقایسه می‌شوند وقتی محتویاتشان قابل مقایسه باشند، و به صورت نوع جمعی که واریانت را می‌پیچد چاپ می‌شوند:

```v
type Shape = Circle | Rectangle

struct Circle {
    radius f64
}

struct Rectangle {
    width  f64
    height f64
}

fn main() {
    a := Shape(Circle{radius: 1.0})
    b := Shape(Circle{radius: 1.0})
    c := Shape(Rectangle{width: 1.0, height: 2.0})
    println(a == b)
    println(a == c)
    println(a)
}
```
```output
true
false
Shape(Circle{
    radius: 1.0
})
```

### اعلان `type` با یک نوع، یک نوع متمایز است

`type One = Circle` یک نام مستعار نیست: نوعی جدید و نام‌دار است که تنها واریانتش `Circle` است و به صورت `One(Circle{...})` چاپ می‌شود.

### انواع جمع می‌توانند مرجع نگه دارند

یک واریانت می‌تواند مرجع باشد، که مانع کپی کردن فرزندان در یک ساختار بازگشتی می‌شود:

```v
type Node = &Leaf | &Branch

struct Leaf {
    value int
}

struct Branch {
    left  int
    right int
}

fn main() {
    l := &Leaf{value: 1}
    n := Node(l)
    println(n is &Leaf)
    println(match n {
        &Leaf { n.value }
        &Branch { n.left + n.right }
    })
}
```
```output
true
1
```

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| جا گذاشتن یک واریانت در `match` | `` match must be exhaustive `` | شاخه را اضافه کنید یا `else` |
| `else` وقتی همه واریانت‌ها پوشش داده شده‌اند | `` match expression is exhaustive, `else` is unnecessary `` | `else` را حذف کنید |
| `s.radius` بدون باریک‌سازی | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | از شاخه `Circle` یا `if s is Circle` استفاده کنید |
| `s as Circle` روی یک `Rectangle` | panic زمان اجرا: `as cast: cannot cast ...` | اول با `is` بررسی کنید، یا از `match` استفاده کنید |
| افزودن `none` به عنوان واریانت | `` named sum type cannot have none as its variant `` | برای نوع جمع اختیاری از `?Shape` استفاده کنید |
| انتظار ارسال پویای interface | نوع جمع مجموعه‌ای بسته از انواع مشخص است | برای چندریختی باز از interface استفاده کنید |

## مرجع

| شکل | معنی |
|---|---|
| `type S = A ...` | اعلان یک نوع جمع؛ واریانت‌ها با `|` جدا می‌شوند |
| `S(a)` | تبدیل یک واریانت به نوع جمع |
| `match s { A { ... } B { ... } }` | مدیریت هر واریانت، باریک‌شده |
| `s is A` | آزمودن واریانت؛ داخل `if` باریک می‌کند |
| `s as A` | تبدیل به یک واریانت؛ وقتی اشتباه باشد panic می‌کند |

## تمرین‌ها

1. `type Expr = int | string` را تعریف کنید، سپس `describe(e Expr) string` را با یک `match` بنویسید.
2. یک واریانت `Square` به `Shape` اضافه کنید و متد `perimeter()` که هر واریانت را مدیریت می‌کند.
3. یک بار `as` را روی واریانت اشتباه صدا بزنید، panic را بخوانید، سپس با `is` بازنویسی کنید.

## بعدی

[تطبیق الگو](ch06-03-pattern-matching.md)
