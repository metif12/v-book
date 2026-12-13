# ایمبیڈڈ structs

ایمبیڈنگ ایک struct کو فیلڈ نام کے بغیر دوسرے کے اندر رکھتی ہے۔ اندرونی
struct کی فیلڈز اور میتھڈز بیرونی پر پروموٹ ہو جاتے ہیں، اسی طرح V
وراثت کے بغیر "has a" تعلقات بیان کرتا ہے: ایک `Circle` کے پاس ایک `Point`
اور ایک رداس ہے، اور یہ پوائنٹ کی فیلڈز براہ راست استعمال کر سکتا ہے۔

## قدر ایمبیڈ کرنا

بیرونی struct کے اندر ایک لائن پر صرف ٹائپ کا نام لکھیں:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        Name: Name{
            first: 'Ada'
            last:  'Lovelace'
        }
        age:   36
    }
    // Promoted fields: they are read as if they were declared on Person.
    println('${p.first} ${p.last}, ${p.age}')
    println(p.Name.first)
}
```
```output
Ada Lovelace, 36
Ada
```

ایمبیڈڈ فیلڈ اپنا ٹائپ نام رکھتی ہے، اس لیے `p.Name.first` ہمیشہ
صریح شکل کے طور پر دستیاب ہے۔ پروموشن ہی وہ چیز ہے جو `p.first` لکھنے دیتی ہے۔

## پروموٹ شدہ فیلڈز کی ابتدائی قدر

لٹرل اندرونی struct ہاتھ سے بنانے کے بجائے پروموٹ شدہ نام براہ راست سیٹ کر سکتا ہے:

```v
struct Name {
    first string
    last  string
}

struct Person {
    Name
    age int
}

fn main() {
    p := Person{
        first: 'Ada'
        last:  'Lovelace'
        age:   36
    }
    println(p)
}
```
```output
Person{
    Name: Name{
        first: 'Ada'
        last: 'Lovelace'
    }
    age: 36
}
```

دونوں انداز جائز ہیں؛ صریح `Name: Name{...}` شکل زیادہ واضح ہوتی ہے جب
کئی ایمبیڈڈ structs فیلڈ کے نام بانٹتے ہوں۔

## میتھڈز کے لیے ایمبیڈنگ

ایمبیڈ کرنے کی عام وجہ میتھڈ پروموشن ہے۔ ایک چھوٹی قابلِ استعمال ٹائپ
اپنا سلوک ساتھ لے کر آتی ہے:

```v
struct Timestamp {
    created_at i64
}

fn (t Timestamp) age_seconds(now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(note.age_seconds(160))
    println(note.text)
}
```
```output
60
buy milk
```

`Note` کے پاس اپنا `text` ہے اور `Timestamp` سے ملا `age_seconds`، بغیر
کچھ اعلان کیے۔

## نام کے ٹکراؤ کا حل

جب دو ایمبیڈڈ ٹائپس ایک ہی نام ظاہر کریں، حوالہ مبہم ہو جاتا ہے اور
کمپائلر اسے رد کر دیتا ہے:

```v ignore
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.value) // error: ambiguous field `value`
}
```

حل یہ ہے کہ استعمال کی جگہ پر صریح ہوں:

```v
struct Alpha {
    value string = 'from Alpha'
}

struct Beta {
    value string = 'from Beta'
}

struct Outer {
    Alpha
    Beta
}

fn main() {
    o := Outer{}
    println(o.Alpha.value)
    println(o.Beta.value)
}
```
```output
from Alpha
from Beta
```

بیرونی struct پر خود اعلان شدہ فیلڈ اسی نام کی ایک ایمبیڈڈ فیلڈ پر غالب آ جاتی ہے:

```v
struct Base {
    value string = 'base'
}

struct Outer {
    Base
    value string = 'outer'
}

fn main() {
    o := Outer{}
    println(o.value)
    println(o.Base.value)
}
```
```output
outer
base
```

## گہرا جائزہ

### بیرونی میتھڈ پروموٹ شدہ میتھڈ پر غالب آ جاتا ہے

اگر بیرونی ٹائپ کسی ایمبیڈڈ ٹائپ کے میتھڈ جیسا ہی نام رکھنے والا میتھڈ اعلان کرے،
تو براہ راست کالوں کے لیے بیرونی جیت جاتا ہے۔ ایمبیڈڈ میتھڈ فیلڈ کے نام سے
قابلِ رسائی رہتا ہے:

```v
struct Base {
mut:
    n int
}

fn (mut b Base) bump() {
    b.n++
}

fn (b Base) describe() string {
    return 'Base(${b.n})'
}

struct Child {
    Base
    name string
}

fn (c Child) describe() string {
    return 'Child ${c.name} / ${c.Base.describe()}'
}

fn main() {
    mut c := Child{
        Base: Base{n: 1}
        name: 'x'
    }
    c.bump()
    println(c.n)
    println(c.describe())
    println(c.Base.describe())
}
```
```output
2
Child x / Base(2)
Base(2)
```

`c.bump()` پروموٹ شدہ میتھڈ ہے، `c.describe()`، `Child` کا ہے، اور
`c.Base.describe()` ایمبیڈڈ والا۔

### ماڈیولز کے پار، برآمد شدہ ارکان پروموٹ ہوتے ہیں

کسی اور ماڈیول سے `pub` struct ایمبیڈ کرنے سے اس کی `pub` فیلڈز اور
`pub` میتھڈز پروموٹ ہو جاتے ہیں، اس لیے بیرونی ٹائپ انہیں اپنی طرح استعمال کر سکتی ہے:

```v ignore
// in module geo
pub struct Name {
pub:
    first string
}

pub fn (n Name) full() string {
    return n.first
}

// in main
import geo

struct Person {
    geo.Name
    age int
}

fn main() {
    p := Person{
        Name: geo.Name{first: 'Ada'}
        age:  36
    }
    println(p.first)    // promoted pub field
    println(p.full())   // promoted pub method
}
```

### ایمبیڈنگ وراثت نہیں ہے

ایمبیڈڈ struct struct کے اندر ایک قدر ہے، کوئی بیس کلاس نہیں۔ کوئی
ورچوئل ڈسپیچ نہیں: ایمبیڈڈ قدر پر میتھڈ کال اسی قدر کا اپنا
میتھڈ چلاتی ہے۔ اور `Note` وہاں منتقل نہیں ہو سکتا جہاں `Timestamp` چاہیے — اس کے بجائے
`note.Timestamp` دیں:

```v
struct Timestamp {
    created_at i64
}

fn age(t Timestamp, now i64) i64 {
    return now - t.created_at
}

struct Note {
    Timestamp
    text string
}

fn main() {
    note := Note{
        Timestamp: Timestamp{
            created_at: 100
        }
        text:       'buy milk'
    }
    println(age(note.Timestamp, 160))
}
```
```output
60
```

اگر آپ کو پولی مورفزم چاہیے — ایک فنکشن جو کئی ٹائپس قبول کرے — تو اس کے بجائے
انٹرفیس یا سم ٹائپ استعمال کریں؛ دیکھیں
[باب ۶](ch06-enums-and-sum-types.md)۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| دو ایمبیڈڈ `value` فیلڈز کے ساتھ `o.value` | `` ambiguous field `value` `` | قید کریں: `o.Alpha.value` |
| یہ توقع کہ پروموٹ شدہ فیلڈز ذیلی ٹائپ ہیں | `Note` کوئی `Timestamp` نہیں | `note.Timestamp` دیں |
| ایمبیڈڈ struct کی ابتدائی قدر بھول جانا | اسے اس کی صفر قدر ملتی ہے | `Name: Name{...}` یا پروموٹ شدہ فیلڈز سیٹ کریں |
| یہ سمجھنا کہ بیرونی میتھڈ ورچوئلی اوور رائیڈ ہوتا ہے | بیرونی میتھڈ بس نام سے جیت جاتا ہے | اندرونی کے لیے `c.Base.describe()` بلائیں |

## حوالہ

| شکل | مطلب |
|---|---|
| `struct Outer { Inner }` | `Inner` کو قدر کے طور پر ایمبیڈ کریں |
| `Outer{Inner: Inner{...}}` | ایمبیڈڈ قدر کی صریح ابتدائی قدر |
| `Outer{field: ...}` | پروموٹ شدہ فیلڈز کی براہ راست ابتدائی قدر |
| `o.field` | پروموٹ شدہ فیلڈ رسائی |
| `o.Inner.field` | صریح فیلڈ رسائی |
| `o.method()` | پروموٹ شدہ یا اوور رائیڈ شدہ میتھڈ کال |
| `o.Inner.method()` | ایمبیڈڈ ٹائپ کا میتھڈ صریحاً بلائیں |

## مشقیں

1. `Rect` کو `Frame` میں ایمبیڈ کریں اور `Frame` پر ایک پروموٹ شدہ میتھڈ دکھائیں۔
2. دو structs لکھیں جو دونوں `Timestamp` ایمبیڈ کریں، اور ہر ایک پر `age_seconds` بلائیں۔
3. جان بوجھ کر نام کا ٹکراؤ بنائیں اور کال کی جگہ پر صریح ہو کر اسے حل کریں۔

## اگلا

[رسائی کی تعدیل کار](ch05-04-access-modifiers.md)
