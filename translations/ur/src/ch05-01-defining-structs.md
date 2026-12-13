# structs کی تعریف

struct متعلقہ قدروں کو ایک نام کے نیچے گروپ کرتا ہے۔ یہ V کا وہ طریقہ ہے جس سے وہ
ڈیٹا رکھنے والی نئی ٹائپ بناتا ہے، اور یہی وہ شکل ہے جو پروگرام کے زیادہ تر ڈیٹا کی ہوتی ہے۔
یہ صفحہ خود اعلان کا احاطہ کرتا ہے: فیلڈز، لٹرلز، ڈیفالٹس، اپ ڈیٹ
نحو، اور وہ ایٹریبیوٹس جو بدلتے ہیں کہ struct کیسے بنتی یا رکھی جاتی ہے۔

## بنیادی باتیں

اعلان فیلڈز کو `name type` کے طور پر درج کرتا ہے:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    println(p)
    println('${p.x}, ${p.y}')
}
```
```output
Point{
    x: 1
    y: 2
}
1, 2
```

لٹرل مقامی بھی ہو سکتا ہے — قدریں اعلان کی ترتیب کی پیروی کرتی ہیں — اور ایک
خالی لٹرل ہر چھوڑی گئی فیلڈ کو اس کے ڈیفالٹ سے بھر دیتا ہے:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := Point{x: 1, y: 2}
    q := Point{3, 4}
    empty := Point{}
    println(p)
    println(q)
    println(empty)
}
```
```output
Point{
    x: 1
    y: 2
}
Point{
    x: 3
    y: 4
}
Point{
    x: 0
    y: 0
}
```

مقامی لٹرلز مختصر ہوتے ہیں، لیکن کسی فیلڈ کی ترتیب بدلنے یا نئی فیلڈ داخل ہونے پر خاموشی سے
ٹوٹ جاتے ہیں۔ ایک جوڑے سے لمبی کسی بھی چیز کے لیے نام والی فیلڈز استعمال کریں۔

فیلڈز ڈیفالٹ طور پر غیر تبدیل پذیر ہیں، `mut` متغیر کے ذریعے بھی۔ کسی
فیلڈ میں اسمائن کرنے کے لیے، خود فیلڈ کو `mut:` کے نیچے (یا اِن لائن
`mut` کے ساتھ) اعلان کرنا ہوتا ہے، اور متغیر بھی `mut` ہونا چاہیے:

```v
struct Counter {
mut:
    value int
}

fn main() {
    mut c := Counter{value: 1}
    c.value++
    println(c.value)
}
```
```output
2
```

## ڈیفالٹ قدریں

فیلڈ ڈیفالٹ اعلان میں لکھا جاتا ہے اور جب بھی کوئی لٹرل وہ فیلڈ سیٹ نہ کرے
لاگو ہوتا ہے:

```v
struct Options {
mut:
    verbose bool   = true
    retries int    = 3
    label   string = 'default'
}

fn main() {
    o := Options{}
    println('${o.verbose} ${o.retries} ${o.label}')
    custom := Options{
        retries: 0
        label:   'custom'
    }
    println('${custom.verbose} ${custom.retries} ${custom.label}')
}
```
```output
true 3 default
true 0 custom
```

ڈیفالٹ کے بغیر، فیلڈ کو اپنی ٹائپ کی صفر قدر ملتی ہے: `0`، `false`، `''`،
`[]int{}` وغیرہ۔ اسی لیے `Point{}` کمپائل ہوتا ہے حالانکہ یہ کوئی فیلڈ نہیں بتاتا۔

## لازمی فیلڈز

`@[required]` یہ سہولت چھین لیتا ہے: فیلڈ ہر لٹرل میں سیٹ ہونی چاہیے۔

```v ignore
struct Request {
    id int @[required]
}

fn main() {
    r := Request{} // error: field `Request.id` must be initialized
}
```

```v
struct Request {
    id int @[required]
}

fn main() {
    r := Request{id: 1}
    println(r)
}
```
```output
Request{
    id: 1
}
```

## نیسٹڈ لٹرلز

جس فیلڈ کی ٹائپ کوئی اور struct ہو، وہ ایک اور لٹرل سے بھری جاتی ہے۔ اندرونی
فیلڈ کا نام بائیں، قدر دائیں لکھی جاتی ہے:

```v
struct Notes {
    count int
}

struct User {
    name  string
    notes Notes
}

fn main() {
    u := User{
        name:  'Ada'
        notes: Notes{
            count: 12
        }
    }
    println('${u.name} has ${u.notes.count} notes')
}
```
```output
Ada has 12 notes
```

`v fmt` لٹرل کی فیلڈ کے نام سیدھ میں کرتا ہے، اسی لیے مثالوں میں
کولن ایک کالم میں دکھتے ہیں۔

## struct اپ ڈیٹ نحو

`...u`، `u` کی ہر فیلڈ نئے لٹرل میں کاپی کرتا ہے، پھر اس کے بعد درج فیلڈز
اس پر غالب آ جاتی ہیں جو آپ بدلنا چاہتے ہیں:

```v
struct User {
    name string
    age  int
}

fn birthday(u User) User {
    return User{
        ...u
        age: u.age + 1
    }
}

fn main() {
    u := User{name: 'Ada', age: 36}
    older := birthday(u)
    println(older)
}
```
```output
User{
    name: 'Ada'
    age: 37
}
```

یہ V کا اختیاری کنسٹرکٹر دلیلوں کا متبادل ہے: سورس struct
بورنگ فیلڈز مہیا کرتا ہے، اور کال کی جگہ صرف وہی نام لیتی ہے جو بدلتا ہے۔

## آخری struct دلیلیں

`@[params]` سے نشان زد struct کو آخری لٹرل کے طور پر دیا جا سکتا ہے جس کا نام اور
بریسز چھوڑ دیے جاتے ہیں:

```v
@[params]
struct ButtonConfig {
    text  string
    width int = 70
}

fn make_button(c ButtonConfig) string {
    return '${c.text}:${c.width}'
}

fn main() {
    println(make_button(text: 'OK', width: 100))
    println(make_button())
}
```
```output
OK:100
:70
```

`@[params]` کے بغیر، آخری کال کو کم از کم ایک فیلڈ درکار ہوتی:
`make_button(text: '')`۔ اسی طرح V نام والی اور اختیاری دلیلیں حاصل کرتا ہے
بغیر انہیں زبان میں شامل کیے۔

## حوالہ لٹرلز اور گمنام structs

`&T{...}` ایک struct قدر بناتا ہے اور اس کا حوالہ دیتا ہے؛ فیلڈ رسائی
ویسی ہی دکھتی ہے:

```v
struct Point {
    x int
    y int
}

fn main() {
    p := &Point{x: 10, y: 20}
    println(p.x)
    println(typeof(p).name)
}
```
```output
10
&Point
```

struct کو نام کی ضرورت نہیں جب وہ ایک ہی بار استعمال ہو، مثلاً بحیثیت
پیرامیٹر یا فیلڈ ٹائپ:

```v
fn describe(p struct {
    x int
    y int
}) string {
    return '(${p.x}, ${p.y})'
}

fn main() {
    p := struct {
        x int
        y int
    }{
        x: 3
        y: 4
    }
    println(describe(p))
}
```
```output
(3, 4)
```

یہ ایک بار کی شکلوں کے لیے سہل ہیں؛ جب شکل دوبارہ استعمال ہونے لگے تو اسے
نام دے دیں۔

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

## اگلا

[میتھڈز](ch05-02-methods.md)
