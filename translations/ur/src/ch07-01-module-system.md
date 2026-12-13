# ماڈیول سسٹم

ایک V پروگرام ماڈیولز کا مجموعہ ہے۔ ماڈیول `.v` فائلوں کی ایک ڈائریکٹری ہے جو
ایک نام کی جگہ بانٹتی ہے: اس ڈائریکٹری کا ہر اعلان باقی ہر ایک کو نظر آتا ہے،
چاہے وہ کسی بھی فائل میں ہو۔ امپورٹس ماڈیولز کو جوڑتے ہیں، اور ماڈیول
کا نام وہی ہے جو آپ ڈاٹ سے پہلے لکھتے ہیں۔

اسی ڈیزائن کی وجہ سے V پروجیکٹ بڑھتے ہوئے بھی پڑھنے کے قابل رہتا ہے۔ آپ کوڈ کو
ذمہ داری کے مطابق فولڈرز میں تقسیم کرتے ہیں، ہر فولڈر کو ایک نام کی جگہ ملتی ہے، اور ایک فائل
دوسرے فولڈر تک صرف صریح `import` سے پہنچ سکتی ہے۔

## بنیادی باتیں

### ایک پروگرام ایک ماڈیول ہے

ہر `.v` فائل کسی ماڈیول کی ہوتی ہے۔ داخلی نقطہ `main` ماڈیول میں `fn main()` ہے،
اور بغیر ماڈیول اعلان والی فائل `main` کا حصہ ہے:

```v
fn main() {
    println('hello from module main')
}
```
```output
hello from module main
```

اعلان صراحتاً لکھنا بھی جائز ہے، اور مفید ہے جب فائل
واضح طور پر داخلی نقطہ نہ ہو:

```v
module main

fn main() {
    println('explicit module main')
}
```
```output
explicit module main
```

### ماڈیول امپورٹ کرنا

`import` دوسرا ماڈیول فائل میں لاتا ہے۔ پھر آپ اس کے عوامی
اعلانات ماڈیول کے نام سے بلاتے ہیں:

```v
import math

fn main() {
    println(math.sqrt(16))
    println(math.max(2, 7))
}
```
```output
4.0
7
```

امپورٹ فی فائل ہے، فی پروجیکٹ نہیں۔ اسی ماڈیول کی دوسری فائل کو بھی اپنا
`import` لکھنا ہوگا اگر وہ بھی `math` استعمال کرنا چاہے۔

### آپ کا اپنا ماڈیول

ماڈیول بس آپ کے کوڈ کے ساتھ والی ایک ڈائریکٹری ہے:

```
my_project/
├── v.mod
├── main.v
└── calc/
    ├── calc.v
    └── extra.v
```

`calc/calc.v` ماڈیول اعلان کرتا ہے اور `pub` سے نشان زد کرتا ہے کہ باہر والے کیا استعمال کر سکتے ہیں:

```v ignore
module calc

pub const version = '1.0'

pub fn add(a int, b int) int {
    return a + b
}

fn secret() int {
    return 42
}
```

`calc/extra.v` اسی ماڈیول کی دوسری فائل ہے۔ یہ نام کی جگہ بانٹتی ہے، اس لیے
بغیر کچھ امپورٹ کیے `add` اور `secret` کو بلاتی ہے:

```v ignore
module calc

pub fn double(x int) int {
    return add(x, x)
}

pub fn answer() int {
    return secret()
}
```

`main.v` ڈائریکٹری کو اس کے ماڈیول نام سے امپورٹ کرتا ہے:

```v ignore
import calc

fn main() {
    println(calc.add(2, 3))
    println(calc.double(4))
    println(calc.answer())
    println(calc.version)
}
```

### پروجیکٹ چلانا

دو مختلف کمانڈز ہیں، اور فرق اہم ہے:

```bash
v run .          # compile every .v file in the main module directory
v run main.v     # compile just this file
```

`v run .` پروجیکٹ کی کمانڈ ہے۔ اگر `main.v` کسی مددگار کو بلائے جو
`util.v` میں ہو، صرف `v run .` اسے دیکھتا ہے؛ `v run main.v` کہتا ہے `unknown function:
helper`۔ کثیر الفائلی پروگرام بناتے وقت `v run .` استعمال کریں۔

### انتخابی امپورٹس اور ایلیاسز

مکمل امپورٹ واحد شکل نہیں۔ گھنگھرے بریسز مخصوص نام اسکوپ میں لاتے ہیں، اور `as` ماڈیول کا نام بدل دیتا ہے:

```v
import math as m

fn main() {
    println(m.abs(-3))
}
```
```output
3
```

```v
import math { max, min }

fn main() {
    println(max(2, 7))
    println(min(2, 7))
}
```
```output
7
2
```

انتخابی امپورٹ بھی ماڈیول امپورٹ ہی ہے — کمپائلر جانچتا ہے کہ آپ کی درج کردہ ہر قدر موجود اور عوامی ہے۔

### ذیلی ماڈیولز

ماڈیول ڈائریکٹری کے اندر کی ڈائریکٹری ایک ذیلی ماڈیول ہے۔ اس کا ماڈیول نام اس کی
اپنی ڈائریکٹری کا نام ہے، اور امپورٹ راستہ انہیں ڈاٹ سے جوڑتا ہے:

```
shapes/
├── shapes.v          module shapes
└── circle/
    └── circle.v      module circle
```

```v ignore
// shapes/circle/circle.v
module circle

import math

pub fn area(r f64) f64 {
    return math.pi * r * r
}

pub fn name() string {
    return 'circle'
}
```

```v ignore
// main.v
import shapes.circle

fn main() {
    println(circle.area(2))
    println(circle.name())
}
```

امپورٹ راستہ `shapes.circle` ہے، لیکن آپ جس نام سے بلاتے ہیں وہ آخری حصہ ہے:
`circle.area`، نہ کہ `shapes.circle.area`۔

### v.mod

`v.mod` پروجیکٹ کی جڑ کو نشان زد کرتا ہے اور اس کی وضاحت کرتا ہے:

```v ignore
Module {
    name: 'my_project'
    description: 'My first V project'
    version: '0.1.0'
    license: 'MIT'
    dependencies: []
}
```

عام بلڈ کو اس کی ضرورت نہیں — `v run .` بغیر اس کے بھی فولڈر کمپائل کرتا ہے —
لیکن VPM، `v link` اور ڈیپنڈنسی کی تحلیل اسے پڑھتے ہیں، اس لیے ہر وہ پروجیکٹ جسے
شیئر یا انسٹال کیا جائے گا، اسے رکھنا چاہیے۔ `dependencies` فہرست وہی ہے جو
بغیر دلیلوں والا `v install` انسٹال کرتا ہے۔

### ماڈیول کی ابتدا

ماڈیول `fn init()` اعلان کر سکتا ہے۔ یہ ماڈیول امپورٹ ہونے پر ایک بار چلتا ہے،
`main` سے پہلے:

```v ignore
// db/db.v
module db

fn init() {
    println('db ready')
}

pub fn connect() string {
    return 'connected'
}
```

`init` کو چھوٹا رکھیں۔ یہ امپورٹ کے ضمنی اثر کے طور پر چلتا ہے، جو اسے ایسے کام کے لیے
بُرا مقام بناتا ہے جو کالر کو متوقع نہ ہو۔

## گہرا جائزہ

- **ہر ماڈیول کی ایک نام کی جگہ۔** ڈائریکٹری کی تمام فائلیں اسے بانٹتی ہیں۔ فائل کی ترتیب
  اہم نہیں، اور `calc.v` کا نجی مددگار `extra.v` سے قابلِ کال ہے۔
- **ماڈیول کا نام ڈائریکٹری کے نام سے مطابقت رکھنا چاہیے۔** ڈائریکٹری `calc` جس کی
  فائل کہے `module maths`، اس پیغام کے ساتھ ناکام ہوتی ہے `bad module definition: main.v imports
  module "calc" but calc/calc.v is defined as module 'maths'`۔
- **تلاش کا راستہ** پروجیکٹ فولڈر، `vlib` (معیاری لائبریری)، اور
  عالمی ماڈیول فولڈرز (VMODULES) ہے۔ اسی لیے `import math` معیاری
  لائبریری ڈھونڈتا ہے جبکہ `import calc` آپ کا فولڈر ڈھونڈتا ہے۔
- **کمپائل ٹائم مقام کے کانسٹنٹس۔** `@MOD` موجودہ ماڈیول کا نام اور
  `@FILE` موجودہ فائل کا راستہ ہے:

  ```v
  fn main() {
      println(@MOD)
  }
  ```
```output
main
```

  لائبریری ماڈیول میں `@MOD` اس ماڈیول کا نام پرنٹ کرتا ہے؛ پروگرام میں یہ
  `main` پرنٹ کرتا ہے۔
- **دستاویزات مرئیت کی پیروی کرتی ہیں۔** `v doc calc` ماڈیول کی
  عوامی API پرنٹ کرتا ہے — کانسٹنٹس، فنکشنز، ٹائپس اور میتھڈز جو `pub` ہیں — جو
  یہ دیکھنے کا تیز طریقہ ہے کہ ماڈیول اصل میں کیا ظاہر کرتا ہے۔
- **معیاری لائبریری کا نام دہرائیں نہیں۔** `math` نامی مقامی ماڈیول
  C سطح پر `vlib/math` سے ٹکراتا ہے (`conflicting types for 'math__abs'`)۔
  پروجیکٹ سے مخصوص نام چنیں۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `calc` نامی ڈائریکٹری میں `module maths` | `bad module definition: main.v imports module "calc" but calc/calc.v is defined as module 'maths'` | ماڈیول کا نام ڈائریکٹری کے نام کے برابر کریں |
| `v run main.v` جب مددگار `util.v` میں ہو | `unknown function: helper` | `v run .` استعمال کریں |
| ماڈیول امپورٹ کرنا اور کبھی استعمال نہ کرنا | وارننگ: `module 'os' is imported but never used` | امپورٹ ہٹائیں، یا `import os as _` لکھیں |
| ماڈیول کا نام معیاری لائبریری کے کسی ماڈیول پر رکھنا | بلڈ کے وقت C سطح پر ٹائپ کا ٹکراؤ | منفرد ماڈیول نام چنیں |
| `import shapes.circle` کے لیے `shapes.circle.area()` بلانا | `shapes` پر `unknown function` | `circle.area()` بلائیں |
| امپورٹ کردہ فنکشن پر `pub` بھول جانا | `function ... is private` | اعلان کو `pub` نشان زد کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `module name` | اس فائل کا ماڈیول اعلان کریں (`main` کے لیے اختیاری) |
| `import m` | ماڈیول `m` امپورٹ کریں، `m.fn()` سے بلائیں |
| `import m { a, b }` | ماڈیول `m` امپورٹ کریں، `a` اور `b` اسکوپ میں لائیں |
| `import m as x` | ماڈیول `m` امپورٹ کریں، `x.fn()` سے بلائیں |
| `import parent.child` | ذیلی ماڈیول امپورٹ کریں، `child.fn()` سے بلائیں |
| `pub fn f()` | فنکشن دوسرے ماڈیولز کو برآمد کریں |
| `pub const c = 1` | کانسٹنٹ برآمد کریں |
| `pub struct S {}` | ٹائپ برآمد کریں |
| `fn init()` | ماڈیول امپورٹ ہونے پر ایک بار چلائیں |
| `@MOD` / `@FILE` | موجودہ ماڈیول نام / فائل راستہ |
| `v run .` | موجودہ ڈائریکٹری میں main ماڈیول بنائیں اور چلائیں |
| `v run file.v` | ایک فائل بنائیں اور چلائیں |
| `v doc m` | ماڈیول `m` کی عوامی API پرنٹ کریں |

## مشقیں

1. `pub fn hello(name string) string` والا `greet` ماڈیول بنائیں، اسے
   `main.v` سے امپورٹ کریں، اور پروجیکٹ `v run .` سے چلائیں۔
2. ایک پروگرام کو ایک ہی ماڈیول کی دو فائلوں میں تقسیم کریں: `util.v` میں نجی مددگار
   جسے `main.v` استعمال کرے۔ تصدیق کریں کہ `v run main.v` ناکام ہوتا ہے اور `v run .`
   کامیاب ہوتا ہے۔
3. `shapes/circle` ذیلی ماڈیول شامل کریں اور اسے `shapes.circle` کے طور پر امپورٹ کریں۔ سمجھائیں
   کہ کال `circle.area(2)` کیوں ہے اور `shapes.circle.area(2)` کیوں نہیں۔

## اگلا

[مرئیت](ch07-02-visibility.md)
