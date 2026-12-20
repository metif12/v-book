# باب ۶: Enums اور سم ٹائپس

"مقررہ مجموعے میں سے ایک" کے لیے دو ٹائپس۔ enum نام والے کانسٹنٹس کے مقررہ مجموعے
میں سے ایک ہے — ایک رنگ، ایک حالت، ایک سمت۔ سم ٹائپ *ٹائپس* کے
مقررہ مجموعے میں سے ایک ہے — کوئی شکل جو یا دائرہ ہے یا مستطیل، کوئی قدر
جو یا int ہے یا string۔ دونوں جانچی گئی ٹائپس ہیں، اور دونوں
`match` کے ساتھ فطری جوڑ بناتی ہیں، جو V کی پیٹرن میچنگ کی ساخت ہے۔

## Enums

enum ویریئنٹس کا ایک مجموعہ اعلان کرتا ہے۔ ہر ویریئنٹ کی ایک انٹیجر قدر ہوتی ہے، اور
کمپائلر جانچتا ہے کہ enum ٹائپ کی قدر انہی میں سے ایک ہے:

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

`match` شاخ کے اندر `.red`، `Color.red` کا مخفف ہے۔ Enums صریح قدریں بھی رکھ سکتے
ہیں (`ok = 200`)، چھوٹی انٹیجر بنیاد استعمال کر سکتے ہیں (`enum Code as u8`)،
`@[flag]` سے بٹ فلیگز کا کام کر سکتے ہیں، اور `int` سے اور اس میں کنورٹ ہو سکتے ہیں۔
یہ سب [enums](ch06-01-enums.md) پر ہے۔

## سم ٹائپس

سم ٹائپ موجودہ ٹائپس کے اتحاد کا نام دیتی ہے:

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

`Circle` شاخ کے اندر کمپائلر جانتا ہے کہ `s` ایک `Circle` ہے، اس لیے
`s.radius` جائز ہے۔ یہی تنگ کرنا اصل مقصود ہے: match ہر
ویریئنٹ سنبھالتا ہے، اور ہر شاخ درست ٹائپ دیکھتی ہے۔ مکمل کہانی، بشمول `is`
جانچیں اور `as` کاسٹس، [سم ٹائپس](ch06-02-sum-types.md) پر ہے۔

## پیٹرن میچنگ

`match` قدر کا شاخوں سے موازنہ کرتا ہے اور پہلی جو فٹ ہو چلا دیتا ہے۔ یہ
ایک اظہار بھی ہے، اس لیے قدر پیدا کر سکتا ہے:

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

`if v := x` آپشنل کو صرف اسی صورت کھولتا ہے جب اس میں قدر ہو — یہ کئی
پیٹرن شکلوں میں سے ایک ہے جو [پیٹرن میچنگ](ch06-03-pattern-matching.md) میں بیان ہیں۔

## گہرا جائزہ: جامعیت یکساں نہیں

سم ٹائپ پر match کو ہر ویریئنٹ کا احاطہ کرنا ہوتا ہے، ورنہ کمپائلر اسے رد کر دیتا ہے۔
enum پر match اسی طرح جانچا *نہیں* جاتا: کوئی ویریئنٹ چھوڑ دینے سے کمپائل ہو جاتا ہے،
اور غیر مطابقت پذیر قدر کسی غیر متعین نتیجے میں گر جاتی ہے۔ ہمیشہ ہر enum
ویریئنٹ درج کریں، یا `else` شامل کریں۔ یہ عدم توازن آسانی سے نظر انداز ہو جاتا ہے اور
یاد رکھنے کے قابل ہے؛ یہ [پیٹرن میچنگ](ch06-03-pattern-matching.md) پر دکھایا گیا ہے۔

## اس باب میں

| صفحہ | کیا بیان کرتا ہے |
|---|---|
| [enums](ch06-01-enums.md) | ویریئنٹس، قدریں، `from`، فلیگز، بنیادی ٹائپس |
| [سم ٹائپس](ch06-02-sum-types.md) | ٹائپس کے اتحاد، `is`، `as`، میتھڈز، جامعیت |
| [پیٹرن میچنگ](ch06-03-pattern-matching.md) | `match` کی شکلیں، رینجز، آپشنز، `match true` سے گارڈز |
| [structs، enums اور match](ch06-04-by-example-structs-and-enums.md) | |

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| enum پر `else` کے بغیر اور ویریئنٹ چھوڑ کر `match` | کمپائل ہو جاتا ہے؛ غیر مطابقت پذیر قدر غیر متعین نتیجہ دیتی ہے | ہر ویریئنٹ کا احاطہ کریں یا `else` شامل کریں |
| سم ٹائپ پر `else` کے بغیر اور ویریئنٹ چھوڑ کر `match` | `` match must be exhaustive `` | شاخ شامل کریں، یا `else` |
| `Circle` شاخ سے باہر `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | پہلے `match` یا `is` سے تنگ کریں |
| int سے `Color(2)` کاسٹ | `` casting numbers to enums, should be done inside `unsafe{}` blocks `` | `Color.from(2)` استعمال کریں |
| آپشن پر قدر کے خلاف `match` | `` only checks against none `` | پہلے کھولیں: `if v := x { ... }` |

## مشقیں

1. ٹریفک لائٹ کو `next()` میتھڈ والے enum کے طور پر ماڈل بنائیں، اور اس پر match کریں۔
2. `type Expr = int | string` تعریف کریں اور `describe(e Expr) string` لکھیں۔
3. enum پر ایسا match لکھیں جو ایک ویریئنٹ چھوڑ دے، پھر `else` شامل کریں اور فرق سمجھائیں۔

## اگلا

[باب ۷: ماڈیولز اور پیکجز](ch07-modules-and-packages.md)
