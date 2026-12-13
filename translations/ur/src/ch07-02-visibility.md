# مرئیت

ماڈیول ایک سرحد ہے، اور مرئیت طے کرتی ہے کہ اسے کیا عبور کرتا ہے۔ V
ڈیفالٹ طور پر سب کچھ چھپا لیتا ہے: کوئی اعلان صرف اپنے ماڈیول کے اندر قابلِ استعمال ہے جب تک
آپ اسے `pub` نشان زد نہ کریں۔ یہ ڈیفالٹ جان بوجھ کر ہے — ماڈیول کی سطح چھوٹی رہتی ہے
جب تک اس کا مصنف اسے نہ کھولے — اور کمپائلر اسے ہر استعمال کی جگہ نافذ کرتا ہے۔

## بنیادی باتیں

ایک چھوٹے لائبریری ماڈیول اور اسے امپورٹ کرنے والے پروگرام سے شروع کریں:

```v ignore
// lib/lib.v
module lib

pub const version = '1.0'

pub fn answer() int {
    return helper()
}

fn helper() int {
    return 42
}
```

```v ignore
// main.v
import lib

fn main() {
    println(lib.answer())   // OK: answer is pub
    println(lib.version)    // OK: version is pub
    // println(lib.helper()) // error: function `lib.helper` is private
}
```

`helper` پھر بھی چلتا ہے — `answer` اسے ماڈیول کے اندر بلاتا ہے — لیکن
`lib` سے باہر کا کوڈ اس کا نام نہیں لے سکتا۔

### ٹائپس کی بھی مرئیت ہے

```v ignore
// lib/lib.v
module lib

pub struct User {
pub:
    name string
}

struct Session {
    token string
}

pub enum Role {
    admin
    guest
}

enum Secret {
    one
}
```

`main` سے `lib.User` اور `lib.Role` استعمال ہو سکتے ہیں؛ `lib.Session` اور
`lib.Secret` نہیں:

```v ignore
import lib

fn main() {
    u := lib.User{name: 'Ada'}
    println(u.name)
    println(lib.Role.admin)
    // s := lib.Session{}  // error: struct `lib.Session` was declared as private
    // println(lib.Secret.one) // error: enum `lib.Secret` is private
}
```

### میتھڈز

میتھڈ ریسیور والا فنکشن ہے، اس لیے وہ بھی کسی اور کی طرح `pub` لیتا ہے:

```v ignore
module lib

pub struct Counter {
mut:
    n int
}

pub fn (mut c Counter) inc() {
    c.n++
}

fn (c Counter) reset() {
    // private: only lib can call this
}
```

دوسرے ماڈیول سے `inc` قابلِ کال ہے اور `reset` نہیں
(`method 'lib.Counter.reset' is private`)۔

### فیلڈز

struct فیلڈز کی اپنی مرئیت ہوتی ہے، struct سے آزاد۔
تعدیل کار حصہ ہیڈر یا اِن لائن سابقے ہوتے ہیں:

```v
struct Account {
mut:
    balance int
pub:
    owner string
pub mut:
    note string
}

fn main() {
    mut a := Account{
        balance: 10
        owner:   'Ada'
        note:    'first'
    }
    a.balance += 5
    a.note = 'second'
    println('${a.owner} ${a.balance} ${a.note}')
}
```
```output
Ada 15 second
```

مالک ماڈیول کے اندر ہر فیلڈ قابلِ رسائی ہے۔ دوسرے ماڈیول سے وہی struct
بالکل مختلف پڑھا جاتا ہے:

| فیلڈ تعدیل کار | اسی ماڈیول میں | دوسرے ماڈیول میں |
|---|---|---|
| (کوئی نہیں) | پڑھنا + لکھنا | کوئی رسائی نہیں |
| `mut` | پڑھنا + لکھنا | کوئی رسائی نہیں |
| `pub` | پڑھنا + لکھنا | پڑھنا |
| `pub mut` | پڑھنا + لکھنا | پڑھنا + لکھنا |

دو قطاریں لوگوں کو حیران کرتی ہیں:

- `pub` عوامی ہے مگر ماڈیول سے باہر **صرف پڑھنے** کے لیے۔ اس میں اسمائن کرنا ناکام ہوتا ہے
  `field 'b' of struct 'lib.Mixed' is immutable` کے ساتھ۔
- `pub mut` ماڈیول سے باہر بھی عوامی **اور قابلِ تحریر** ہے۔ یہ "صرف والد ماڈیول
  میں تبدیل پذیر" نہیں ہے۔

Struct لٹرلز بھی یہی قواعد مانتے ہیں۔ دوسرے ماڈیول سے آپ `pub`
اور `pub mut` فیلڈز سیٹ کر سکتے ہیں، لیکن نجی فیلڈ کا نام لینا ناکام ہوتا ہے
`cannot access private field 'a' on 'lib.Mixed'` کے ساتھ۔

## گہرا جائزہ

- **مرئیت فی ماڈیول ہے، فی فائل نہیں۔** `lib/` کی دو فائلیں رسائی
  بانٹتی ہیں۔ `lib.v` کا نجی فنکشن اسی ڈائریکٹری کی `other.v` سے قابلِ کال ہے۔
- **`v doc` API کا منظر ہے۔** `v doc lib` صرف برآمد شدہ
  اعلانات پرنٹ کرتا ہے: عوامی کانسٹنٹس، فنکشنز، ٹائپس، فیلڈز اور میتھڈز۔ اگر
  اس آؤٹ پٹ سے کوئی چیز غائب ہو، دوسرے ماڈیولز اسے استعمال نہیں کر سکتے۔
- **خرابیاں ماڈیول کا راستہ بتاتی ہیں۔** پیغامات میں مکمل راستہ شامل ہوتا ہے، جیسے
  `function 'modC.lib.priv_fn' is private`، جو درست مگر طویل ہے۔
- **ٹائپ پر `pub` اس کی فیلڈز پر `pub` سے الگ ہے۔** نجی فیلڈز والا عوامی struct
  معمول ہے: کالر اسے رکھ اور منتقل کر سکتے ہیں، لیکن چھپی حالت صرف آپ کا
  ماڈیول پڑھ یا لکھ سکتا ہے۔
- **ٹائپ ایلیاسز شفاف ہیں۔** 0.5.3 میں غیر برآمد شدہ `type Alias = string`
  دوسرے ماڈیول سے بھی حل ہو جاتا ہے، کیونکہ ایلیاس اپنی بنیادی ٹائپ سے بدل دیا جاتا ہے۔
  پھر بھی اسے `pub` نشان زد کریں: `v doc` نجی ایلیاس چھوڑ دیتا ہے، اس لیے یہ
  دستاویزی API کا حصہ نہیں۔
- **`pub mut` فیلڈز کے بجائے میتھڈز کو ترجیح دیں۔** عوامی تبدیل پذیر فیلڈ کسی بھی
  امپورٹر کو آپ کی شرائط توڑنے دیتی ہے۔ نجی فیلڈ اور `pub fn` میتھڈز
  جانچیں ایک ہی جگہ رکھتے ہیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| دوسرے ماڈیول سے نجی فنکشن بلانا | `function 'lib.priv_fn' is private` | اسے `pub` نشان زد کریں، یا عوامی ریپر ظاہر کریں |
| نجی کانسٹنٹ پڑھنا | `constant 'lib.priv_c' is private` | `pub` شامل کریں |
| نجی struct استعمال کرنا | `struct 'lib.PrivStruct' was declared as private to module 'lib'` | اسے `pub struct` اعلان کریں |
| نجی فیلڈ پڑھنا | `field 'lib.Mixed.a' is not public` | فیلڈ کو `pub` نشان زد کریں |
| `pub` فیلڈ میں لکھنا | `field 'b' of struct 'lib.Mixed' is immutable` | `pub mut` یا سیٹر میتھڈ استعمال کریں |
| یہ توقع کہ `mut` فیلڈ برآمد کرے گا | دوسرے ماڈیولز پھر بھی اسے نہیں دیکھ سکتے | `pub mut` استعمال کریں |
| لٹرل میں نجی فیلڈ کا نام لینا | `cannot access private field 'a' on 'lib.Mixed'` | کنسٹرکٹر فنکشن استعمال کریں |
| نجی میتھڈ بلانا | `method 'lib.PubStruct.priv_method' is private` | میتھڈ میں `pub` شامل کریں |

## حوالہ

| اعلان | ماڈیول سے باہر نظر آتا ہے؟ |
|---|---|
| `fn f()` | نہیں |
| `pub fn f()` | ہاں |
| `const c = 1` | نہیں |
| `pub const c = 1` | ہاں |
| `struct S {}` | نہیں |
| `pub struct S {}` | ہاں |
| `enum E {}` / `pub enum E {}` | نہیں / ہاں |
| `type A = int` / `pub type A = int` | ایلیاس دونوں طرح حل ہوتا ہے؛ `pub` اسے دستاویز کرتا ہے |
| `fn (s S) m()` | نہیں |
| `pub fn (s S) m()` | ہاں |

## مشقیں

1. نجی `balance` فیلڈ اور عوامی `balance()` و `deposit()` میتھڈز والا `bank` ماڈیول بنائیں۔
   `main` سے بیلنس بدلنے کی کوشش کریں اور خرابی پڑھیں۔
2. اسی struct میں ایک `pub` فیلڈ اور ایک `pub mut` فیلڈ شامل کریں۔ دوسرے
   ماڈیول سے دریافت کریں کہ کس میں اسمائن کر سکتے ہیں اور کس میں نہیں۔
3. اپنے ماڈیول پر `v doc` چلائیں اور اس کا آؤٹ پٹ سورس سے موازنہ کریں۔ کون سے
   اعلانات غائب ہو گئے؟

## اگلا

[VPM](ch07-03-vpm.md)
