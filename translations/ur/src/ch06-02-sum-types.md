# سم ٹائپس

سم ٹائپ ایسی ٹائپ ہے جو دوسری ٹائپس کے مقررہ مجموعے میں سے بالکل ایک رکھتی ہے۔ یہ
"یہ قدر یا دائرہ ہے یا مستطیل" کا V کا جواب ہے، بغیر
انٹرفیس یا بغیر ٹائپ کے بلاک کی طرف بھاگے: کمپائلر ہر
ممکن ویریئنٹ جانتا ہے، اور `match` ہر ایک کو درست فیلڈز کے ساتھ سنبھال سکتا ہے۔

## بنیادی باتیں

سم ٹائپ `type Name = A | B | C` سے اعلان کریں:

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

جہاں `Shape` چاہیے وہاں `Circle` دینا خودکار طور پر کنورٹ ہو جاتا ہے۔ `Circle`
شاخ کے اندر کمپائلر `s` کو `Circle` تک تنگ کر دیتا ہے، اس لیے `s.radius` جائز ہے۔
کنورژن صریح بھی ہو سکتا ہے: `Shape(c)`۔

## `is` اور `as`

`is` ویریئنٹ جانچتا ہے، اور `if` کے اندر ٹائپ تنگ کر دیتا ہے:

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

`as` سم قدر کو ویریئنٹ میں بدل دیتا ہے جب آپ پہلے ہی جانتے ہوں کہ کون سا ہے:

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

غلط ویریئنٹ پر `as` کاسٹ کمپائل خرابی نہیں بلکہ رن ٹائم پینک ہے۔
پینک یوں پڑھا جاتا ہے: `as cast: cannot cast main.Rectangle to main.Circle`۔ `match`
یا `is` جانچ کو ترجیح دیں۔

## ایک شاخ میں کئی ویریئنٹس

شاخ ایک سے زیادہ ٹائپ درج کر سکتی ہے جب انہیں ایک ہی طرح سنبھالا جائے:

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

شاخ ایک ہی ویریئنٹ تک تنگ نہیں ہوتی، اس لیے آپ اس کے اندر ویریئنٹ سے مخصوص
فیلڈز نہیں پڑھ سکتے۔

## سم ٹائپ پر میتھڈز

میتھڈز کسی بھی اور ٹائپ کی طرح سم ٹائپ سے جڑتے ہیں، اور ہر ایک
`self` پر match کرتا ہے:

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

## بنیادی ٹائپس اور ارےز بطور ویریئنٹس

ویریئنٹس لازماً structs نہیں ہوتے — کوئی بھی ٹائپ چلتی ہے، بشمول بنیادی ٹائپس،
ارےز اور حوالہ جات:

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

## گہرا جائزہ

### Matches جامع ہونے چاہیے

ہر سم ٹائپ ویریئنٹ کو `match` میں آنا چاہیے، ورنہ کمپائلر اسے رد کر دیتا ہے:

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

جب ہر ویریئنٹ کا احاطہ ہو جائے تو `else` شامل کرنا خود ایک خرابی ہے: کمپائلر
کہتا ہے کہ match جامع ہے اور `else` غیر ضروری۔ `else` صرف تب استعمال کریں جب
کوئی ویریئنٹ واقعی غیر سنبھالا ہو۔

### برابری اور پرنٹنگ

سم قدریں `==` اور `!=` سے موازنہ ہوتی ہیں جب ان کے پے لوڈز ہوں، اور
سم ٹائپ کی شکل میں پرنٹ ہوتی ہیں جو ویریئنٹ کو لپیٹے ہوئے ہے:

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

### ایک ٹائپ والا `type` اعلان ایک الگ ٹائپ ہے

`type One = Circle` ایلیاس نہیں: یہ ایک نیا نام والا ٹائپ ہے جس کا واحد ویریئنٹ
`Circle` ہے، اور یہ `One(Circle{...})` پرنٹ ہوتا ہے۔

### سم ٹائپس حوالہ جات رکھ سکتی ہیں

ویریئنٹ حوالہ بھی ہو سکتا ہے، جو کسی ری کرسیو ساخت کو اس کے بچوں کی
کاپی سے بچاتا ہے:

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

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `match` میں ویریئنٹ چھوڑ دینا | `` match must be exhaustive `` | شاخ یا `else` شامل کریں |
| جب سب ویریئنٹس کا احاطہ ہو تو `else` | `` match expression is exhaustive, `else` is unnecessary `` | `else` ہٹا دیں |
| تنگ کیے بغیر `s.radius` | `` field `radius` does not exist ... in these sumtype `Shape` variants `` | `Circle` شاخ یا `if s is Circle` استعمال کریں |
| `Rectangle` پر `s as Circle` | رن ٹائم پینک: `as cast: cannot cast ...` | پہلے `is` سے جانچیں، یا `match` استعمال کریں |
| `none` کو ویریئنٹ کے طور پر شامل کرنا | `` named sum type cannot have none as its variant `` | آپشنل سم ٹائپ کے لیے `?Shape` استعمال کریں |
| انٹرفیس کے ڈائنامک ڈسپیچ کی توقع | سم ٹائپ ٹھوس ٹائپس کا بند مجموعہ ہے | کھلے پولی مورفزم کے لیے انٹرفیس استعمال کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `type S = A ...` | سم ٹائپ اعلان کریں؛ ویریئنٹس `|` سے الگ ہوتے ہیں |
| `S(a)` | ویریئنٹ کو سم ٹائپ میں کنورٹ کریں |
| `match s { A { ... } B { ... } }` | ہر ویریئنٹ سنبھالیں، تنگ کر کے |
| `s is A` | ویریئنٹ جانچیں؛ `if` کے اندر تنگ کرتا ہے |
| `s as A` | ویریئنٹ میں کنورٹ کریں؛ غلط ہونے پر پینک |

## مشقیں

1. `type Expr = int | string` تعریف کریں، پھر `match` کے ساتھ `describe(e Expr) string` لکھیں۔
2. `Shape` میں `Square` ویریئنٹ اور `perimeter()` میتھڈ شامل کریں جو ہر ویریئنٹ سنبھالے۔
3. ایک بار غلط ویریئنٹ پر `as` بلائیں، پینک پڑھیں، پھر اسے `is` سے دوبارہ لکھیں۔

## اگلا

[پیٹرن میچنگ](ch06-03-pattern-matching.md)
