# آپشن ٹائپ

آپشن ایسی قدر ہے جو غائب ہو سکتی ہے: `?T` یا تو ایک `T` ہے یا `none`۔ V میں
`null` نہیں ہے، اس لیے "یہاں کچھ نہیں ہے" ایک ٹائپ ہے جسے کمپائلر آپ سے سنبھلوانا چاہتا ہے۔
میپ میں ناکام تلاش یا کوئی ایسی کھوج جو کچھ نہ ملے، آپشن واپس کرتی ہے۔

## بنیادی باتیں

`?T` واپس کرنے والا فنکشن یا تو قدر دیتا ہے یا `none`:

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

`or` بلاک صرف تب چلتا ہے جب نتیجہ `none` ہو، اور اس کا آخری اظہار
متبادل ہے۔ آپشن کو سیدھا پرنٹ کرنے سے اس کا ریپر دکھتا ہے: `Option(5)`۔

## آپشن بنانا

کاسٹ سے کسی بھی اظہار کو آپشن میں بدلا جا سکتا ہے، اور کئی معیاری
عمل پہلے ہی آپشن واپس کرتے ہیں — مثلاً میپ میں تلاش:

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

struct کی فیلڈ بھی اختیاری ہو سکتی ہے، اسی طرح کوئی کنفگ "سیٹ نہیں" کا اظہار کرتا ہے:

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

## کھولنا (unwrapping)

چار شکلیں زیادہ تر کوڈ ڈھانپ لیتی ہیں۔ پہلی ایک ڈیفالٹ ہے:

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

دوسری فنکشن چھوڑ دیتی ہے — `main` میں `or { return }`، کسی اور آپشن فنکشن میں
`or { return none }`:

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

تیسری `if` گارڈ ہے، جو صرف اپنی کامیابی شاخ میں کھولتا ہے:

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

چوتھی `?` سے `none` کو کالر تک بھیجتی ہے:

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

`?` صرف اس فنکشن میں جائز ہے جو خود بھی آپشن واپس کرے۔

## گہرا جائزہ

**`or` کو قدر کی ٹائپ دینی ہوتی ہے، ورنہ فنکشن چھوڑنا ہوتا ہے۔** `x or { none }` کمپائل
خرابی ہے: بلاک کو `int` دینا ہے، `none` نہیں۔ جب آگے بڑھانا مقصود ہو تو
`or { return none }` لکھیں۔

**آپشن بولین نہیں ہے۔** `if x` جہاں `x`، `?int` ہے، "non-bool
type `?int` used as if condition" کے ساتھ ناکام ہوتا ہے۔ `if x != none`، `if` گارڈ، یا `or` استعمال کریں۔

**`if x != none` صرف شاخ کے اندر کھولتا ہے۔** باہر `x` دوبارہ آپشن
ہے:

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

پہلی لائن `6` پرنٹ کرتی ہے؛ دوسری `Option(5)`، کیونکہ جانچ نے
متغیر نہیں بدلا۔

**`match` بھی نہیں کھولتا۔** `none` شاخ کام کرتی ہے، لیکن `else` شاخ
پھر بھی آپشن وصول کرتی ہے:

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

یہ `some Option(5)` پرنٹ کرتا ہے۔ جب کھلی ہوئی قدر چاہیے تو `or` یا `if` گارڈ کو ترجیح دیں۔

**آپشنز قدر کے مطابق موازنہ ہوتے ہیں۔** `==` اور `!=` ایک ہی ٹائپ کے دو آپشنز کے درمیان، اور
`none` کے خلاف چلتے ہیں:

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

**`?` اور `!` بدلے جا سکتے نہیں۔** `?` صرف آپشن آگے بڑھاتا ہے؛ رزلٹ کال پر
یہ ڈیپریکیٹ ہے ("propagating a Result like an Option is
deprecated, use `r(n)!`")۔ آپشن کال پر `!` کمپائل خرابی ہے۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `x := f()` جب `f`، `?T` واپس کرتا ہے | کمپائل خرابی: کال کے پاس `or` بلاک یا `?` ہونا چاہیے | `or { ... }` شامل کریں یا آگے بڑھائیں |
| `if x` جہاں `x`، `?int` ہے | کمپائل خرابی: غیر bool ٹائپ | `if x != none` یا `if` گارڈ |
| `or { none }` | کمپائل خرابی: بلاک کو `T` دینا ہوتا ہے | `or { return none }` |
| آپشن فنکشن پر `f()!` | کمپائل خرابی: `!` رزلٹس آگے بڑھاتا ہے | `f()?` یا `or` |
| رزلٹ فنکشن پر `r()?` | ڈیپریکیشن خرابی | `r()!` |
| `if x != none` کے بعد `x` کو `int` کی طرح استعمال کرنا | یہ پھر بھی آپشن ہے | استعمال شاخ کے اندر رکھیں |
| یہ سمجھنا کہ `match` کا `else` کھولتا ہے | یہ پھر بھی آپشن رکھتا ہے | `or` یا گارڈ استعمال کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `?T` | ایک `T` یا `none` |
| `none` | غائب قدر |
| `?int(x)` | صریح آپشن قدر |
| `x or { fallback }` | کھولیں، یا متبادل استعمال کریں |
| `x or { return none }` | کھولیں، یا آگے بھیجیں |
| `x or { panic('message') }` | کھولیں، یا ختم کر دیں |
| `x?` | `none` آگے بھیجیں (کالر `?T` واپس کرتا ہے) |
| `if x := f() { } else { }` | کامیابی شاخ میں کھولیں |
| `if x != none { }` | جانچیں، شاخ کے اندر کھولا ہوا |
| `m[key]` | میپ میں تلاش، پہلے ہی آپشن |
| `x == y`، `x == none` | آپشن کی برابری |

## مشقیں

1. `first_even(items []int) ?int` لکھیں جو پہلا جفت عدد واپس کرے، یا
   `none`۔ اسے ایک ڈیفالٹ کے ساتھ اور `?` پروپیگیشن کے ساتھ بلائیں۔
2. کسی struct کو اختیاری فیلڈ دیں۔ اسے `or` سے پڑھیں، `none` اسمائن کریں، دوبارہ پڑھیں،
   اور دونوں آؤٹ پٹس کی وضاحت کریں۔
3. `!int` فنکشن کے اندر سے `?int` فنکشن بلائیں۔ خرابی پڑھیں، پھر
   ایسے `or` بلاک سے درست کریں جو خرابی واپس کرے۔

## اگلا

[رزلٹ ٹائپ](ch09-02-result-type.md)
