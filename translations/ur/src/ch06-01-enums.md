# Enums

enum ایک ایسی ٹائپ ہے جس میں نام والی قدروں کا مقررہ مجموعہ ہوتا ہے۔ یہ کانسٹنٹس کے مجموعے کو
ایسی ٹائپ میں بدل دیتی ہے جسے کمپائلر جانچ سکتا ہے، اس لیے جو فنکشن `Color` لیتا ہے
اسے ہفتے کا دن نہیں دیا جا سکتا۔ ہر ویریئنٹ کے پیچھے ایک انٹیجر قدر ہوتی ہے،
جس سے enums سستے، ہیش کے قابل اور آسانی سے کنورٹ ہونے والے ہو جاتے ہیں۔

## enum کا اعلان

```v
enum Direction {
    up
    down
    left
    right
}

fn turn(d Direction) Direction {
    return match d {
        .up { .right }
        .right { .down }
        .down { .left }
        .left { .up }
    }
}

fn main() {
    mut steps := Direction.up
    println(steps)
    steps = turn(steps)
    println(steps)
    println(int(steps))
}
```
```output
up
right
3
```

`match` شاخ کے اندر `.up` کا مطلب `Direction.up` ہے — ٹائپ تو پہلے ہی
اس قدر سے معلوم ہے جس کا موازنہ ہو رہا ہے۔ مخفف اسمائنمنٹ میں بھی چلتا ہے
جب ہدف ٹائپ معلوم ہو (`steps = .left`)۔

## قدریں اور کنورژن

ڈیفالٹ طور پر پہلا ویریئنٹ `0` ہے اور ہر اگلا ایک زیادہ، اس لیے
enum `int` میں کنورٹ ہو جاتا ہے:

```v
enum HttpStatus {
    ok        = 200
    not_found = 404
    failure   = 500
}

fn main() {
    println(int(HttpStatus.ok))
    println(HttpStatus.not_found)
    println(int(HttpStatus.not_found))
}
```
```output
200
not_found
404
```

کسی صریح قدر کے بعد، گنتی اسی سے جاری رہتی ہے:

```v
enum Code {
    a = -1
    b
    c = 10
    d
}

fn main() {
    println('${int(Code.a)} ${int(Code.b)} ${int(Code.c)} ${int(Code.d)}')
}
```
```output
-1 0 10 11
```

`b` یعنی `0` (`-1` کے بعد ایک) اور `d` یعنی `11` (`10` کے بعد ایک)۔

`E.from(n)` دوسری سمت جاتا ہے اور رزلٹ واپس کرتا ہے، کیونکہ ہر انٹیجر
ویریئنٹ نہیں ہوتا:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := Color.from(1) or {
        println('bad value')
        return
    }
    println(c)
    fallback := Color.from(9) or { Color.red }
    println(fallback)
}
```
```output
green
red
```

حد سے باہر عدد کے لیے `from`، `invalid value` کے ساتھ ناکام ہوتا ہے۔

## `str()` اور حسب منشا نام

`str()` ویریئنٹ کی شناخت کنندہ بطور اسٹرنگ واپس کرتا ہے، اور `println` اسی کو استعمال کرتا ہے:

```v
enum Theme {
    light
    dark
}

fn main() {
    println(Theme.light)
    println(Theme.dark.str())
}
```
```output
light
dark
```

اپنا `str()` میتھڈ تعریف کرنا اس ڈیفالٹ کو بدل دیتا ہے:

```v
enum Color {
    red
    green
    blue
}

fn (c Color) str() string {
    return match c {
        .red { 'RED' }
        .green { 'GREEN' }
        .blue { 'BLUE' }
    }
}

fn main() {
    println(Color.red)
    println('${Color.green}')
}
```
```output
RED
GREEN
```

## بنیادی انٹیجر ٹائپس

ڈیفالٹ طور پر بنیادی ٹائپ `int` ہے۔ `as` کوئی چھوٹی چن لیتا ہے، جو
قدر کا سائز کم کر دیتی ہے:

```v
enum Small as u8 {
    a
    b
    c
}

fn main() {
    println(sizeof(Small))
    println(int(Small.c))
    println(Small.b)
}
```
```output
1
2
b
```

## فلیگ enums

`@[flag]` ویریئنٹس کو بٹ فلیگز بنا دیتا ہے — قدریں `1`، `2`، `4`، ... — اس لیے وہ
`|` سے جڑتے ہیں اور `&` یا `.has()` سے جانچے جاتے ہیں:

```v
@[flag]
enum Permission {
    read
    write
    exec
}

fn main() {
    p := Permission.read | Permission.exec
    println(p)
    println(p.has(.read))
    println(p.has(.write))
    println(int(p))
}
```
```output
Permission{.read | .exec}
true
false
5
```

فلیگز آپشن سیٹس کے لیے بہترین ہیں جو ایک انٹیجر کے طور پر سفر کرتے ہیں۔

## Enums بطور میپ کلید

Enums ہیش کے قابل ہیں، اس لیے میپ کلیدوں کے طور پر خوب چلتے ہیں — حالتوں کا جدول، یا
ہر آپشن کا لیبل:

```v
enum Theme {
    light
    dark
}

fn main() {
    labels := {
        Theme.light: 'Light'
        Theme.dark:  'Dark'
    }
    println(labels[Theme.dark])
    println(labels[Theme.light])
}
```
```output
Dark
Light
```

## گہرا جائزہ

### قدریں منفرد ہونی چاہیے

ایک ہی قدر والے دو ویریئنٹس کمپائل خرابی ہیں:

```v ignore
enum Dup {
    x = 1
    y = 1 // error: enum value `1` already exists
}
```

جب نقول جان بوجھ کر ہوں تو کمپائلر `@[_allow_multiple_values]` تجویز کرتا ہے — مثلاً
ایک ہی حالت کے ایلیاسز — لیکن اسے کم استعمال کریں،
کیونکہ `str()` اور `from()` نقول میں سے صرف ایک کا نام لے سکتے ہیں۔

### صرف برابری متعین ہے

`==` اور `!=` enums پر چلتے ہیں؛ ترتیب نہیں:

```v ignore
enum Color {
    red
    green
}

fn main() {
    println(Color.red < Color.green) // error: only `==` and `!=` are defined on `enum`
}
```

جب موازنہ یا حساب درکار ہو تو `int()` سے کنورٹ کریں۔

### انٹیجر سے enum میں کاسٹ غیر محفوظ ہے

`E.from(n)` جانچا جاتا ہے؛ خام کاسٹ نہیں، اور V اس کا اقرار چاہتا ہے:

```v
enum Color {
    red
    green
    blue
}

fn main() {
    c := unsafe { Color(2) }
    println(c)
}
```
```output
blue
```

### enum matches جامعیت کے لیے جانچے نہیں جاتے

سم ٹائپ پر match کے برعکس، enum پر match کو ہر
ویریئنٹ کا احاطہ کرنا لازم نہیں۔ اگر قدر کسی شاخ میں نہ آئے، نتیجہ غیر متعین ہوتا ہے — اکثر صفر
قدر، کبھی اس سے بدتر۔ ہمیشہ ہر ویریئنٹ کا احاطہ کریں، یا `else` شامل کریں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| ایک ہی قدر والے دو ویریئنٹس | `` enum value `1` already exists `` | ہر ایک کو منفرد قدر دیں، یا `@[_allow_multiple_values]` سے اجازت لیں |
| `Color.red < Color.green` | `` only `==` and `!=` are defined on `enum` `` | `int(a) < int(b)` موازنہ کریں |
| `unsafe` کے بغیر `Color(2)` | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` استعمال کریں |
| enum پر غیر جامع `match` | کمپائل ہوتا ہے؛ غیر مطابقت پذیر قدریں غیر متعین نتیجہ دیتی ہیں | ہر ویریئنٹ درج کریں یا `else` شامل کریں |
| یہ توقع کہ `str()` حسب منشا لیبل دے گا | یہ شناخت کنندہ واپس کرتا ہے جب تک آپ اوور رائیڈ نہ کریں | `fn (e E) str() string` تعریف کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `enum E { a b c }` | قدریں `0`، `1`، `2` والے ویریئنٹس |
| `enum E { a = 10 b }` | صریح اور جاری قدریں |
| `enum E as u8` | چھوٹی بنیادی انٹیجر ٹائپ |
| `@[flag] enum E` | بٹ فلیگز: `1`، `2`، `4`، ... |
| `E.a` / `.a` | مکمل / مخفف ویریئنٹ |
| `int(e)` | بنیادی انٹیجر |
| `e.str()` | ویریئنٹ کا نام، یا آپ کی اوور رائیڈ |
| `E.from(n)` | انٹیجر سے `!E` |
| `unsafe { E(n) }` | انٹیجر سے غیر جانچا کاسٹ |

## مشقیں

1. ٹریفک لائٹ کو `next()` میتھڈ والے enum کے طور پر ماڈل بنائیں جو سرخ، سبز، پیلا گھمائے۔
2. ہفتے کے دنوں کے لیے enum لکھیں جس میں `is_weekend() bool` میتھڈ ہو۔
3. اجازتوں کا `@[flag]` enum بنائیں جس کی قدریں `read`، `write`، `exec` ہوں؛ دو کو جوڑیں اور ہر ایک کو `has()` سے جانچیں۔

## اگلا

[سم ٹائپس](ch06-02-sum-types.md)
