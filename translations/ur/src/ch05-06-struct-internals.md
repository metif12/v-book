# Struct Internals

## پرنٹ کرنا اور موازنہ کرنا

`println` struct کو فیلڈ بہ فیلڈ پرنٹ کرتا ہے، اور ایک ہی ٹائپ کے دو structs
`==` سے موازنہ ہوتے ہیں:

```v
struct Point {
    x int
    y int
}

fn main() {
    a := Point{x: 1, y: 2}
    b := Point{x: 1, y: 2}
    println(a)
    println(a == b)
    println(a == Point{x: 1, y: 3})
}
```
```output
Point{
    x: 1
    y: 2
}
true
false
```

`str()` میتھڈ والا struct اس کے ذریعے پرنٹ ہوتا ہے — دیکھیں
[میتھڈز](ch05-02-methods.md)۔

## گہرا جائزہ

### struct اسمائنمنٹ فیلڈز کاپی کرتی ہے، ان کے پیچھے کا ڈیٹا نہیں

Structs ویلیو ٹائپس ہیں: `b := a` ہر فیلڈ کاپی کرتا ہے۔ اسکیلر فیلڈز کے لیے یہ
مکمل کاپی ہے، لیکن ارے، میپ اور اسٹرنگ فیلڈز ہیڈرز ہیں جو
مشترکہ ڈیٹا کی طرف اشارہ کرتے ہیں، اس لیے کاپی اسی بفر کو ایلیاس کرتی ہے:

```v
struct Inner {
mut:
    n int
}

struct Holder {
mut:
    inner Inner
    items []int
}

fn main() {
    mut h := Holder{
        inner: Inner{n: 1}
        items: [1, 2]
    }
    mut h2 := h
    h2.inner.n = 99
    h2.items[0] = 99
    println(h.inner.n)
    println(h.items)
    println(h2.inner.n)
    println(h2.items)
}
```
```output
1
[99, 2]
99
[99, 2]
```

`h.inner.n` بدستور `1` رہتا ہے، لیکن `h.items` بھی بدل جاتا ہے۔ جب کاپی
آزاد ہونی چاہیے تو ارے فیلڈ کلون کریں: `h2.items = h.items.clone()`۔

### لے آؤٹ اور ایٹریبیوٹس

struct فیلڈز سیدھ کے لیے پیڈ کی جاتی ہیں، جو عام طور پر آپ کی خواہش ہی ہے اور
کبھی کبھی وہ چیز ہے جس سے بچنا لازم ہوتا ہے جب struct C میں داخل ہو:

```v
@[packed]
struct Packed {
    a u8
    b u32
}

struct Unpacked {
    a u8
    b u32
}

fn main() {
    println(sizeof(Packed))
    println(sizeof(Unpacked))
}
```
```output
5
8
```

`@[packed]` پیڈنگ ہٹا دیتا ہے (یہاں `8` کے بجائے `5` بائٹس)۔ اسے
بائنری فارمیٹس اور C انٹراپ کے لیے استعمال کریں، جہاں لے آؤٹ معاہدے کا حصہ ہوتا ہے۔

ایک بائٹ کی فیلڈ `u8` لکھی جاتی ہے: موجودہ V میں `byte` کوئی ٹائپ نہیں، اس لیے
`b byte` نامعلوم ٹائپ کی خرابی دیتا ہے۔

فیلڈ کا نام کوئی کی ورڈ بھی ہو سکتا ہے، جیسے `type` — فیلڈ کی جگہ پر یہ
قبول ہوتا ہے:

```v
struct Employee {
    type string
    name string
}

fn main() {
    e := Employee{
        type: 'FTE'
        name: 'John'
    }
    println(e.type)
}
```
```output
FTE
```

### `@[noinit]`

struct پر `@[noinit]` اس کے ماڈیول سے باہر ہر لٹرل بلاک کر دیتا ہے، اس لیے
قدر حاصل کرنے کا واحد طریقہ فیکٹری فنکشن ہے۔ اسی طرح کوئی لائبریری تعمیر کے دوران
کوئی شرط نافذ کرتی ہے:

```v ignore
// in module sample
@[noinit]
pub struct Info {
pub:
    data string
}

pub fn new_info(data string) Info {
    return Info{data: data}
}

// in another module
import sample

fn main() {
    // info := sample.Info{data: 'x'} // error: declared with @[noinit]
    info := sample.new_info('x')
    println(info.data)
}
```

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `x int` اعلان شدہ فیلڈ پر `p.x = 5` | `` field `x` of struct `Point` is immutable `` | فیلڈ کو `mut:` کے نیچے اور متغیر کو `mut` اعلان کریں |
| `@[required]` والی فیلڈ چھوڑ دینا | `` field `Request.id` must be initialized `` | اسے لٹرل میں سیٹ کریں |
| فیلڈز کی ترتیب بدلنے کے بعد مقامی لٹرل | قدریں غلط فیلڈز میں چلی جاتی ہیں، یا ٹائپ خرابی | نام والی فیلڈز استعمال کریں |
| یہ توقع کہ struct کاپی ارےز کی گہری کاپی کرتی ہے | دونوں کاپیاں ارے بفر شیئر کرتی ہیں | فیلڈ کو صریحاً کلون کریں |
| `@[params]` فنکشن کو بغیر کسی فیلڈ کے بلانا | صرف `@[params]` کے ساتھ چلتا ہے؛ ورنہ `` expected 1 argument, but got 0 `` | ایٹریبیوٹ شامل کریں یا ایک فیلڈ دیں |
| یہ سمجھنا کہ `@[packed]` مفت ہے | لے آؤٹ بالکل فیلڈ کے سائز ہے، بغیر سیدھ کی پیڈنگ | صرف لے آؤٹ سے متعلق ڈیٹا کے لیے استعمال کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `T{field: value}` | نام والا لٹرل |
| `T{value1, value2}` | مقامی لٹرل، اعلان کی ترتیب |
| `T{}` | ہر فیلڈ اپنے ڈیفالٹ یا صفر قدر پر |
| `&T{...}` | struct قدر کا حوالہ؛ اظہار کی ٹائپ `&T` |
| `...other` | `other` کی ہر فیلڈ کاپی کریں، پھر غالب آئیں |
| `@[required]` | فیلڈ ہر لٹرل میں سیٹ ہونی چاہیے |
| `@[params]` | آخری struct دلیل چھوڑی جا سکتی ہے |
| `@[noinit]` | اعلان کرنے والے ماڈیول سے باہر کوئی لٹرل نہیں |
| `@[packed]` | فیلڈز کے درمیان کوئی پیڈنگ نہیں |
| `struct { ... }` | گمنام struct ٹائپ |

## مشقیں

1. `width` اور `height` والا مستطیل ماڈل بنائیں، اسے `1` کا ڈیفالٹ دیں، اور دو ایسے انسٹانسز پرنٹ کریں جو ایک فیلڈ میں مختلف ہوں۔
2. اپ ڈیٹ نحو سے `fn birthday(u User) User` لکھیں، پھر پرانا اور نیا صارف پرنٹ کریں۔
3. کسی فیلڈ کو `@[required]` نشان زد کریں، تصدیق کریں کہ خالی لٹرل ناکام ہوتا ہے، پھر ایک درست لٹرل بنائیں۔

## Next

[باب ۶: enums اور سم ٹائپس](ch06-enums-and-sum-types.md)
