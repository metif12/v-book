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

## اگلا

[میتھڈز](ch05-02-methods.md)
