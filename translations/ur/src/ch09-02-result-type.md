# رزلٹ ٹائپ

رزلٹ ایسی قدر ہے جو ناکامی اٹھا سکتی ہے: `!T` یا تو ایک `T` ہے یا ایک خرابی۔
استثنا کے برعکس، خرابی ایک عام قدر ہے جو کالر کو واپس دی جاتی ہے، اس لیے
نہ کوئی اسٹیک کھولتا ہے اور نہ کوئی چیز آپ کے کوڈ سے آگے پھینکی جاتی ہے۔ کمپائلر
آپ سے اسے دیکھنے کو کہتا ہے۔

## بنیادی باتیں

`!T` واپس کرنے والا فنکشن یا تو قدر دیتا ہے یا خرابی:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('42') or {
        println('Failed to parse')
        return
    }
    println(n)
}
```
```output
42
```

`or` بلاک ناکامی پر چلتا ہے۔ یہاں ناکامی کی شاخ پرنٹ کر کے واپس آ جاتی ہے، اس لیے
کامیابی کا راستہ `n` سیدھا استعمال کر سکتا ہے۔

## خرابی کی قدر

`or` بلاک کے اندر ناکامی `err` کے طور پر دستیاب ہے، ایک `IError` جس کے ساتھ
پیغام اور عددی کوڈ ہوتا ہے:

```v
fn fail() !int {
    return error_with_code('quota exceeded', 429)
}

fn main() {
    fail() or {
        println('${err.code()}: ${err.msg()}')
    }
}
```
```output
429: quota exceeded
```

`error('message')` کوڈ 0 والی خرابی بناتا ہے؛ `error_with_code` دونوں سیٹ کرتا ہے۔
معیاری لائبریری سے آنے والی خرابیوں کے ساتھ اکثر کوڈ بھی ہوتا ہے — غائب فائل کے لیے `os` کی
خرابی کا کوڈ 2 ہے۔

ایک حقیقت کے قریب ناکامی کا راستہ، اس پیغام کے ساتھ جو پارسر نے پیدا کیا:

```v
import strconv

fn parse_number(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    n := parse_number('4x') or {
        println('Failed to parse: ${err.msg()}')
        -1
    }
    println(n)
}
```
```output
Failed to parse: strconv.atoi: parsing "4x": invalid radix 10 character
-1
```

## ناکامی سنبھالنا

`or` بلاک متبادل قدر پیدا کر سکتا ہے:

```v
import strconv

fn parse(s string) !int {
    return strconv.atoi(s)
}

fn main() {
    println(parse('7') or { 0 })
    println(parse('x') or { -1 })
    x := parse('8') or { panic(err) }
    println(x)
}
```
```output
7
-1
8
```

یہ فنکشن بھی چھوڑ سکتا ہے: `or { return err }` ناکامی کو بغیر بدلے آگے بھیجتا ہے،
اور `or { panic(err) }` ختم کر دیتا ہے۔

`if` گارڈ کامیابی پر کھولتا ہے، اور اس کی `else` شاخ میں `err` ہوتا ہے:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn main() {
    if age := check_age(30) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
    if age := check_age(-1) {
        println('ok ${age}')
    } else {
        println('bad: ${err.msg()}')
    }
}
```
```output
ok 30
bad: age cannot be negative
```

## آگے بڑھانا

کال کے بعد `!` خرابی آپ کے کالر کو واپس کرتا ہے:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age)!
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    println(enter(-1) or { 'denied' })
}
```
```output
welcome, 30
denied
```

`or { return err }` یہی کام صریحاً کرتا ہے، اور یہی محاورہ ہے جب آپ کو
درمیان میں کچھ کوڈ چلانا ہو:

```v
fn check_age(age int) !int {
    if age < 0 {
        return error('age cannot be negative')
    }
    return age
}

fn enter(age int) !string {
    a := check_age(age) or { return err }
    return 'welcome, ${a}'
}

fn main() {
    println(enter(30) or { 'denied' })
    enter(-1) or { println('top: ${err.msg()}') }
}
```
```output
welcome, 30
top: age cannot be negative
```

## گہرا جائزہ

**رزلٹ بغیر قدر بھی ہو سکتا ہے۔** اکیلا `!` کا مطلب "ناکام ہو سکتا ہے، کامیابی پر کچھ
نہیں" — توثیق یا لکھائی کی شکل:

```v
fn check(ok bool) ! {
    if !ok {
        return error('check failed')
    }
}

fn main() {
    check(true) or { println('unreachable') }
    check(false) or { println('caught ${err.msg()}') }
}
```
```output
caught check failed
```

**رزلٹ کئی قدریں بھی اٹھا سکتا ہے۔** `!(int, int)` ایک جوڑا ہے یا خرابی،
اور `or` ایک جوڑا مہیا کرتا ہے:

```v
fn pair(s string) !(int, int) {
    parts := s.split('-')
    if parts.len != 2 {
        return error('need two parts')
    }
    return parts[0].int(), parts[1].int()
}

fn main() {
    a, b := pair('3-4') or { 0, 0 }
    println('${a} ${b}')
    c, d := pair('bad') or { -1, -1 }
    println('${c} ${d}')
}
```
```output
3 4
-1 -1
```

**`main` رزلٹ واپس نہیں کر سکتا۔** `fn main() !` کمپائل خرابی ہے: `main`
قدریں واپس نہیں کر سکتا۔ ناکامی `main` کے اندر سنبھالیں۔

**`?` اور `!` بدلے جا سکتے نہیں۔** رزلٹ کال پر `?` استعمال کرنا
ڈیپریکیٹ ہے — کمپائلر کہتا ہے "propagating a Result like an Option is
deprecated, use `r(n)!`"۔ آپشن کال پر `!` استعمال کرنا کمپائل خرابی ہے ("to
propagate a Result, the call must also return a Result type")۔

**چینلز بند ہونے پر ناکامی بتا سکتے ہیں۔** `ch.close(error('...'))` چینل میں
خرابی رکھتا ہے؛ بفر خالی ہونے کے بعد، اس سے پڑھنا `or` بلاک کو اس خرابی کے ساتھ `err` میں چلاتا ہے:

```v
fn main() {
    ch := chan int{cap: 1}
    ch <- 7
    ch.close(error('producer stopped'))
    println(<-ch or { -1 })
    x := <-ch or {
        println('err: ${err.msg()}')
        -2
    }
    println(x)
}
```
```output
7
err: producer stopped
-2
```

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `x := f()` جب `f`، `!T` واپس کرتا ہے | کمپائل خرابی: کال کے پاس `or` بلاک یا `!` ہونا چاہیے | `or { ... }` یا `!` شامل کریں |
| رزلٹ کو اسٹیٹمنٹ کے طور پر نظر انداز کرنا | وارننگ: اس کے پاس `or` بلاک یا `!` ہونا چاہیے | اسے سنبھالیں |
| رزلٹ پر `r()?` | ڈیپریکیشن خرابی | `r()!` |
| آپشن پر `o()!` | کمپائل خرابی: کال کا رزلٹ واپس کرنا لازم | `o()?` یا `or` |
| `fn main() !` | کمپائل خرابی: `main` قدریں واپس نہیں کر سکتا | خرابی `main` میں سنبھالیں |
| `or`/`else` سے باہر `err` استعمال کرنا | غیر متعین نام | کوڈ بلاک کے اندر لے جائیں |
| `!T` کال کے لیے بغیر قدر والا `or` بلاک | کمپائل خرابی: بلاک کو `T` دینا ہوتا ہے | قدر واپس کریں، یا `return`/`panic` |

## حوالہ

| شکل | مطلب |
|---|---|
| `!T` | ایک `T` یا ایک `IError` |
| `!` | ناکام ہو سکتا ہے، کوئی کامیابی قدر نہیں |
| `error('message')` | کوڈ 0 والی خرابی |
| `error_with_code('message', code)` | کوڈ والی خرابی |
| `x or { fallback }` | کھولیں، یا متبادل استعمال کریں |
| `x or { return err }` | کھولیں، یا آگے بھیجیں |
| `x or { panic(err) }` | کھولیں، یا ختم کر دیں |
| `x!` | خرابی آگے بھیجیں (کالر `!T` واپس کرتا ہے) |
| `if x := f() { } else { }` | کھولیں؛ `else` میں `err` دستیاب ہے |
| `err.msg()`، `err.code()` | خرابی کا پیغام اور کوڈ |
| `!(A, B)` | کئی قدروں والا رزلٹ |

## مشقیں

1. `safe_div(a int, b int) !int` لکھیں جو `b == 0` پر
   `error('division by zero')` واپس کرے۔ اسے ایک بار ڈیفالٹ سے اور ایک بار `return err` سے سنبھالیں۔
2. `!(int, int)` فنکشن لکھیں اور `or` بلاک میں اسے ڈی اسٹرکچر کریں۔
3. ایک چینل کھولیں، اسے `error('stopped')` سے بند کریں، اور موصول کرنے کے
   `or` بلاک سے پیغام پرنٹ کریں۔

## اگلا

[حسب منشا خرابیاں](ch09-03-custom-errors.md)
