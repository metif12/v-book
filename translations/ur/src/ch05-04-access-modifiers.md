# رسائی کی تعدیل کار

V ڈیفالٹ طور پر سب کچھ چھپا لیتا ہے۔ آپ بالکل وہی کھولتے ہیں جو آپ شیئر کرنا چاہتے ہیں، دو
سطحوں پر: پورے اعلانات، اور انفرادی struct فیلڈز۔

## اعلانات اپنے ماڈیول کے لیے نجی ہیں

کوئی فنکشن، struct، enum، کانسٹنٹ یا ٹائپ صرف اپنے
ماڈیول کے اندر نظر آتی ہے جب تک اسے `pub` نشان زد نہ کیا جائے:

```v ignore
module math

fn helper() int {          // private: math only
    return 42
}

pub fn answer() int {      // public: importers can call it
    return helper()
}
```

ایک عوامی فنکشن نجی ٹائپ واپس کر سکتا ہے: کالر قدر اور
اس کی عوامی فیلڈز ٹائپ کا نام لیے بغیر استعمال کر سکتا ہے۔ ماڈیولز کی ترتیب کے لیے
[ماڈیول سسٹم](ch07-01-module-system.md) دیکھیں۔

## struct فیلڈز: پانچ اختیارات

struct فیلڈز ڈیفالٹ طور پر نجی اور غیر تبدیل پذیر ہوتی ہیں۔ `pub` اور `mut` اسے
بدل دیتے ہیں، بطور حصہ ہیڈر یا کسی ایک فیلڈ سے پہلے اِن لائن:

```v
struct Foo {
    a int // private immutable (default)
mut:
    b int // private mutable
    c int // several fields can share one section
pub:
    d int // public immutable (readonly)
pub mut:
    e int // public and mutable
}
```

اِن لائن تعدیل کار اعلان کی ترتیب برقرار رکھتے ہیں:

```v
struct Record {
    a         int
    mut b     int
    pub c     int
    pub mut d int
}
```

اِن لائن تعدیل کار صرف اسی فیلڈ (یا کاما سے الگ گروہ) پر لاگو ہوتا ہے؛
اگلی فیلڈز حصہ کے قواعد پر واپس آ جاتی ہیں۔

## ہر مجموعہ کیا اجازت دیتا ہے

| فیلڈ تعدیل کار | اسی ماڈیول میں | دوسرے ماڈیول میں |
|---|---|---|
| (کوئی نہیں) | پڑھنا | کوئی رسائی نہیں |
| `mut` | پڑھنا + لکھنا | کوئی رسائی نہیں |
| `pub` | پڑھنا | پڑھنا |
| `pub mut` | پڑھنا + لکھنا | پڑھنا + لکھنا |
| `__global` | پڑھنا + لکھنا | پڑھنا + لکھنا |

فیلڈ صرف اسی صورت قابلِ تحریر ہے جب وہ `mut` یا `pub mut` (یا `__global`) ہو:
*متغیر* کو `mut` اعلان کرنا کافی نہیں۔ اکیلا `pub` ہر جگہ صرف پڑھنے کے لیے ہے،
اپنے ماڈیول کے اندر بھی۔

`__global` جان بوجھ کر بدصورت ہے — یہ عالمی جیسی ایسکیپ ہیچ ہے اور
تجویز نہیں کی جاتی۔

## ایک مکمل مثال

نیچے سب کچھ ایک ہی ماڈیول ہے، اس لیے ہر فیلڈ قابلِ رسائی ہے:

```v
struct User {
    name string
pub:
    age int
pub mut:
    email string
}

fn main() {
    mut u := User{name: 'Alice', age: 30, email: 'a@example.com'}
    u.email = 'b@example.com' // writable here: same module
    println('${u.name} ${u.age} ${u.email}')
}
```
```output
Alice 30 b@example.com
```

دوسرے ماڈیول سے وہی struct مختلف نظر آتا ہے:

```v ignore
import app

fn main() {
    mut u := app.User{name: 'Alice', age: 30, email: 'a@example.com'}
    println(u.age)   // OK: pub
    println(u.email) // OK: pub mut is readable outside
    u.email = 'x'    // OK: pub mut is also writable outside
    // println(u.name) // error: private field
}
```

## میتھڈز کی بھی مرئیت ہے

میتھڈ کسی بھی فنکشن کی طرح `pub` ہوتا ہے:

```v
struct Account {
mut:
    balance int
}

pub fn (a Account) balance() int {
    return a.balance
}

fn (mut a Account) deposit(n int) {
    a.balance += n
}

fn main() {
    mut a := Account{}
    a.deposit(10)
    println(a.balance())
}
```
```output
10
```

## گہرا جائزہ

- مرئیت فی ماڈیول جانچی جاتی ہے، فی فائل نہیں: ایک ہی ماڈیول کی دو فائلیں رسائی بانٹتی ہیں۔
- struct پر `pub` اس کی فیلڈز پر `pub` سے الگ ہے — عوامی struct کی فیلڈز پھر بھی نجی ہو سکتی ہیں۔
- نجی فیلڈز پھر بھی ماڈیول کے اندر سے struct لٹرل سے ابتدائی قدر پا سکتی ہیں؛ باہر سے لٹرل ان کا نام نہیں لے سکتا۔
- حالیہ V اِن لائن فیلڈ تعدیل کار (`pub mut d int`) بھی اجازت دیتا ہے، جنہیں vfmt برقرار رکھتا ہے۔

## عام غلطیاں

| غلطی | کیوں | حل |
|---|---|---|
| دوسرے ماڈیول سے `u.name` | نجی فیلڈز صرف ماڈیول کے لیے | کوئی عوامی میتھڈ شامل کریں |
| Struct `pub` ہے، فیلڈز نہیں | فیلڈز کی اپنی مرئیت ہے | فیلڈز کو بھی نشان زد کریں |
| یہ توقع کہ `mut` فیلڈ برآمد کرے گا | `mut` ماڈیول کے لیے نجی ہے | `pub mut` استعمال کریں |
| `pub` فیلڈ میں لکھنا | `pub` ہر جگہ صرف پڑھنے کے لیے | `pub mut` استعمال کریں |

## مشقیں

1. ایسا `BankAccount` بنائیں جس کا بیلنس نجی ہو، اور `pub` میتھڈز `balance()` اور `deposit()` ہوں۔
2. سمجھائیں کہ struct پر `pub` کیا ظاہر کرتا ہے اور کیا نہیں۔
3. `__global` اس طرح کیوں لکھا جاتا ہے؟

## اگلا

[باب ۶: Enums اور سم ٹائپس](ch06-enums-and-sum-types.md)
