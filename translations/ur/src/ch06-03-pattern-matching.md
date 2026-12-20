# پیٹرن میچنگ

`match` V کی کئی راستوں والی شاخ ہے۔ یہ کسی قدر کا پیٹرنز کی فہرست سے
موازنہ کرتا ہے، پہلی شاخ چلاتا ہے جو فٹ ہو، اور — بہت سی زبانوں کے `switch` کے
برعکس — یہ ایک اظہار ہے، اس لیے پوری ساخت قدر پیدا کر سکتی ہے۔
یہ اعداد، اسٹرنگز، رونز، enums، آپشنز اور سم ٹائپس پر چلتا ہے، جس سے یہ
[باب ۶](ch06-enums-and-sum-types.md) کا فطری ساتھی بن جاتا ہے۔

## بنیادی باتیں

ہر شاخ ایک پیٹرن ہے جس کے بعد ایک بلاک۔ `else` وہ پکڑتا ہے جو کسی پیٹرن سے
مطابقت نہ رکھے:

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

کاما ایک شاخ کے لیے کئی قدریں درج کرتا ہے، اور `a...b` ایک شامل رینج ہے:
`3...5` یعنی `3`، `4` اور `5`۔ `else` شاخ وہ قدریں پکڑتی ہے جو پیٹرنز
کا احاطہ نہیں کرتے — اس کے بغیر، غیر مطابقت پذیر `int` خاموشی سے صفر
قدر پیدا کر دیتا ہے۔

یہی شکل اسٹرنگز پر بھی چلتی ہے، اور مطابقت پذیر شاخ کا آخری اظہار
پورے `match` کی قدر ہوتا ہے:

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

## شرائط پر matching

`true` پر matching، `match` کو `if - else if - else` زنجیر میں بدل دیتی ہے:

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

گارڈڈ شاخیں لکھنے کا یہی معیاری طریقہ ہے — ہر شاخ میں ایک شرط،
ترجیحی ترتیب میں۔

## Enums

enum کے لیے، `.variant`، `Enum.variant` کا مخفف ہے، اور شاخیں
اسٹیٹ مشین کی طرح پڑھی جاتی ہیں:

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

## سم ٹائپس

سم ٹائپ پر matching ویریئنٹ ٹائپس کے نام لیتی ہے۔ شاخ کے اندر قدر اسی
ٹائپ تک تنگ ہو جاتی ہے:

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

یہاں کوئی `else` نہیں، اور کمپائلر نافذ کرتا ہے کہ ہر ویریئنٹ کا
احاطہ ہو: غائب شاخ خرابی ہے، اور غیر ضروری `else` بھی خرابی
ہے۔

## آپشنز

آپشنل قدر `none` پر match ہوتی ہے؛ باقی سب `else` میں جاتا ہے:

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

`else` شاخ کے اندر `o` پھر بھی `?int` ہے — قدر استعمال کرنے کے لیے اسے
`if v := o { ... }` یا `or` سے کھولیں۔

## گہرا جائزہ

### رینجز شامل ہیں اور تین نقطے استعمال کرتی ہیں

`1...5` یعنی `1` سے `5` تک۔ خارج والی شکل `1..5` رد کر دی جاتی ہے:

```v ignore
fn main() {
    n := 3
    println(match n {
        1..5 { 'in' } // error: match only supports inclusive (`...`) ranges
        else { 'out' }
    })
}
```

رینجز `int` اور `rune` (اور ان ٹائپس کے کانسٹنٹس) پر چلتی ہیں:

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

### enum matches جانچے نہیں جاتے، سم ٹائپ والے جانچے جاتے ہیں

enum پر `match` ویریئنٹ غائب ہونے پر بھی کمپائل ہو جاتا ہے۔ اگر وہ ویریئنٹ
رن ٹائم پر آ جائے، اظہار غیر متعین نتیجہ دیتا ہے — ایک رن میں خالی
اسٹرنگ، دوسرے میں کریش۔ ہمیشہ ہر ویریئنٹ درج کریں یا
`else` شامل کریں۔

سم ٹائپ پر `match` کمپائل ٹائم پر جانچا جاتا ہے، اس لیے وہاں enums والی
حفاظتی عادت غیر ضروری ہے — اور جب سب کچھ ڈھک جائے تو `else` منع ہے۔

### ارےز مندرجات سے match ہوتے ہیں

پیٹرن ارے بھی ہو سکتا ہے، اور یہ عنصر بہ عنصر موازنہ کرتا ہے:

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

### کیا پیٹرن نہیں ہو سکتا

- Struct لٹرلز: `Point{x: 1, y: 2}` match شاخ میں نحوی خرابی ہے۔
  اس کے بجائے کسی فیلڈ پر match کریں، یا `if` استعمال کریں۔
- آپشن کے اندر کی قدر: `match o { 5 { ... } }` اس پیغام کے ساتھ رد ہوتا ہے:
  `` match expression with Option type only checks against `none` ``۔ پہلے
  کھولیں۔
- رزلٹس کے لیے `ok` / `err` شاخیں: V میں ایسے پیٹرنز نہیں۔ `!T` کو
  `or { ... }` یا `!` سے سنبھالیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| شاخ میں `1..5` | `` match only supports inclusive (`...`) ranges `` | `1...5` لکھیں |
| `else` کے بغیر enum ویریئنٹ چھوڑنا | کمپائل ہوتا ہے؛ رن ٹائم پر غیر متعین نتیجہ | ہر ویریئنٹ کا احاطہ کریں یا `else` شامل کریں |
| سم ٹائپ ویریئنٹ چھوڑنا | `` match must be exhaustive `` | شاخ شامل کریں |
| جامع سم ٹائپ match پر `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` ہٹا دیں |
| آپشن کو قدر کے خلاف match کرنا | `` only checks against `none` `` | `if v := o` سے کھولیں |
| match میں `ok` / `err` | `` undefined ident: `ok` `` | `or { ... }` یا `!` استعمال کریں |
| پیٹرن کے طور پر `Point{x: 1}` | `` invalid expression: unexpected token `{` `` | `p.x` پر match کریں، یا `if` استعمال کریں |

## حوالہ

| پیٹرن | کس سے مطابقت |
|---|---|
| `5` | ایک درست قدر |
| `1, 2` | کئی قدروں میں سے کوئی |
| `1...5` | ایک شامل رینج |
| `'text'` | ایک اسٹرنگ |
| `.variant` | ایک enum ویریئنٹ |
| `Type { ... }` | ایک سم ٹائپ ویریئنٹ، تنگ کر کے |
| `none` | ایک خالی آپشن |
| `else` | جو اوپر کسی سے مطابقت نہ رکھے |
| `match true { cond { ... } }` | بولین شرائط |

## مشقیں

1. رینجز استعمال کرتے ہوئے `fn season(month int) string` لکھیں، غلط مہینوں کے لیے `else` کے ساتھ۔
2. `?string` پر match کریں: خالی صورت کے لیے `none` پرنٹ کریں اور ورنہ قدر کھولیں۔
3. `Shape` میں `Square` ویریئنٹ شامل کریں اور اسے `area` اور ایک نئے `match` میں سنبھالیں جس میں `else` نہ ہو۔

## اگلا

[structs، enums اور match](ch06-04-by-example-structs-and-enums.md)
