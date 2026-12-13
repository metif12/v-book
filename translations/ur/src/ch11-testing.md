# باب ۱۱: ٹیسٹنگ

V کا ٹیسٹ فریم ورک بلٹ اِن ہے: ایک `_test.v` فائل، `test_` سے شروع ہونے والے فنکشنز،
اور ایک کمانڈ۔ کوئی ٹیسٹ رنر انسٹال کرنے کی ضرورت نہیں، کوئی اثبات لائبریری چننی نہیں،
اور کوئی ٹیسٹ ڈبلز جوڑنے نہیں۔

## ٹیسٹ کی شکل

ٹیسٹ ایسی فائل میں رہتا ہے جس کا نام `_test.v` پر ختم ہو، ایسے فنکشن میں جو
`test_` سے شروع ہو:

```v ignore
// math_test.v
module main

fn add(a int, b int) int {
    return a + b
}

fn test_add() {
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
}
```

فائل، یا ڈائریکٹری چلائیں:

```bash
v math_test.v
v test .
```

`_test.v` فائل اپنے الگ پروگرام کے طور پر کمپائل ہوتی ہے، اس لیے عام بلڈ پر بالکل اثر نہیں ڈالتی۔
`v test .` ڈائریکٹری درخت میں چلتا ہے اور اس کے نیچے ہر
`_test.v` فائل چلاتا ہے۔

## assert کیا پرنٹ کرتا ہے

`assert` جانچتا ہے کہ اس کا اظہار سچ ہے، اور ناکام ہونے پر پروگرام
ختم ہو جاتا ہے۔ موازنے کے دونوں طرف کی قدریں پرنٹ ہوتی ہیں، اس لیے غیر متوقع
قدر خود اپنا نام بتا دیتی ہے:

```v
fn parse_size(text string) int {
    assert text.len > 0, 'the size must not be empty'
    return text.int()
}

fn main() {
    println(parse_size('42'))
    println(parse_size('7'))
}
```
```output
42
7
```

یہ کامیاب ہوتا ہے۔ ناکام assert اظہار، دونوں قدریں، اور آپ کا پیغام رپورٹ کرتا ہے۔
`i = 1` کے ساتھ `assert i < 1, 'assertion failed for i: ${i}'` کے لیے:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

پیغام کوئی بھی اسٹرنگ اظہار ہو سکتا ہے، اس لیے یہ لوپ متغیر کو انٹرپولیت کر سکتا ہے۔

## ٹیسٹ فائلیں تفصیل سے

ٹیسٹ فائل عام طور پر وہی ماڈیول اعلان کرتی ہے جس کا کوڈ وہ جانچتی ہے، اس لیے یہ نجی فنکشن بھی
بلا سکتی ہے:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

دو فنکشنز پورے سوٹ کے آس پاس چلتے ہیں: پہلے ٹیسٹ سے پہلے `testsuite_begin` اور آخری کے بعد
`testsuite_end` — جہاں مشترکہ فکسچر کھولا اور دوبارہ بند کیا جاتا ہے۔

ٹیسٹ فنکشن خرابی واپس کر سکتا ہے۔ اگر خرابی فنکشن سے باہر نکل جائے، ٹیسٹ ناکام ہو جاتا ہے،
جس سے ناکامی کا راستہ خرابی کی ٹائپ پر اثبات کیے بغیر جانچا جا سکتا ہے:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

آپ کی `_test.v` فائلوں کے ساتھ `testdata` نامی فولڈر ٹیسٹ
رنر نظر انداز کرتا ہے، اس لیے یہ فکسچر رکھ سکتا ہے: پارس کرنے والی ٹیکسٹ فائلیں، جان بوجھ کر توڑے گئے
V سورسز، اور وہ سب کچھ جو ٹیسٹ کو پڑھنا ہو۔ `@VEXE` کمپائلر کا
راستہ رکھتا ہے، اس لیے ٹیسٹ جان سکتا ہے کہ کس ٹول چین کے تحت چل رہا ہے:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## ذیلی مجموعہ چلانا

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` گلوب پیٹرنز کی کاما سے الگ فہرست لیتا ہے۔ وائلڈ کارڈ کے بغیر
پیٹرن ٹیسٹ کے نام سے بالکل مطابق ہوتا ہے؛ `test_add*`، `test_add` اور
`test_add_negative` سے مطابقت رکھتا ہے۔ جس `_test.v` فائل میں کوئی مطابق فنکشن نہ ہو، وہ مکمل طور پر
چھوڑ دی جاتی ہے۔

`-stats` ہر ٹیسٹ کا نام، وقت، اور کتنے اثبات کیے، رپورٹ کرتا ہے:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## گہرا جائزہ

**Asserts جاری رہ سکتے ہیں۔** پروٹوٹائپ کے دوران، ختم ہونے والا assert پہلی ناکامی کے بعد کی سب
چیز چھپا دیتا ہے۔ فنکشن کو `@[assert_continues]` سے نشان زد کریں اور ہر ناکام assert پرنٹ ہوگا اور
فنکشن جاری رہے گا:

```v
@[assert_continues]
fn check(values []int) {
    assert values.len > 2
    assert values[0] == 1
}

fn main() {
    check([1, 2, 3])
    println('all checks done')
}
```
```output
all checks done
```

ناکام رن ہر assert رپورٹ کرتا ہے، پہلے پر رک کر نہیں:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

یہ ایٹریبیوٹ ٹیسٹ فنکشنز میں بھی کام کرتا ہے: اس والا ناکام ٹیسٹ ہر ناکام assert رپورٹ کرتا ہے،
صرف پہلا نہیں۔

**Asserts پروڈکشن بلڈز سے غائب ہو جاتے ہیں۔** پروگرام `-prod` کے ساتھ کمپائل ہونے پر
ہر `assert` ہٹا دیا جاتا ہے۔ Asserts ڈویلپمنٹ کے دوران کسی شرط کو دستاویز کرتے ہیں؛
وہ توثیق کی تہہ نہیں ہیں۔ جو پروگرام غلط ان پٹ کو رد کرنے کے لیے assert پر انحصار کرے،
پروڈکشن میں اس کی ایسی کوئی جانچ نہیں رہتی۔

**`-stats` فی ٹیسٹ اثبات گنتا ہے۔** رپورٹ میں گنتی اس فنکشن میں چلے asserts کی تعداد ہے،
جو یہ دیکھنے کا تیز طریقہ ہے کہ کوئی ٹیسٹ جلدی واپس آ رہا ہے۔

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| فائل کا نام `_test.v` نہ ہونا | `v test` اسے نظر انداز کرتا ہے | `name_test.v` کر دیں |
| فنکشن کا نام `test_` سے شروع نہ ہونا | یہ نہیں چلتا | اس کے آگے `test_` لگائیں |
| `v -assert continues` | نامعلوم آپشن | `@[assert_continues]` استعمال کریں |
| پروڈکشن میں assert پر انحصار | `-prod` اسے ہٹا دیتا ہے | صریحاً توثیق کریں |
| ٹیسٹ کا اتفاقاً خرابی واپس کرنا | ٹیسٹ "failed propagation" کے ساتھ ناکام ہوتا ہے | اسے سنبھالیں، یا اس پر اثبات کریں |
| پیغام کے بغیر assert | رپورٹ صرف اظہار دکھاتی ہے | `, 'context ${x}'` شامل کریں |

## حوالہ

| شکل | مطلب |
|---|---|
| `_test.v` | وہ لاحقہ جو ٹیسٹ فائل کو نشان زد کرتا ہے |
| `fn test_name()` | ایک ٹیسٹ فنکشن |
| `assert cond, 'message'` | جانچیں، ناکامی پر ختم کریں |
| `@[assert_continues]` | ہر ناکامی رپورٹ کریں اور جاری رکھیں |
| `testsuite_begin` / `testsuite_end` | سوٹ سے پہلے/بعد چلائیں |
| `testdata/` | فکسچر فولڈر جسے رنر نظر انداز کرتا ہے |
| `@VEXE` | V کمپائلر کا راستہ |
| `v test .` | ڈائریکٹری کے نیچے ہر ٹیسٹ چلائیں |
| `v test file_test.v` | ایک ٹیسٹ فائل چلائیں |
| `v -stats test .` | فی ٹیسٹ وقت اور اثبات کی گنتی |
| `v test . -run-only PAT` | صرف مطابق ٹیسٹ چلائیں |
| `-prod` | تمام asserts ہٹا دیتا ہے |

## مشقیں

1. اپنے پہلے لکھے گئے کسی فنکشن کے لیے `_test.v` فائل لکھیں، کامیابی کے راستے کا ایک ٹیسٹ اور
   ناکامی کے راستے کا ایک۔
2. کسی ٹیسٹ فنکشن کو `@[assert_continues]` نشان زد کریں، اسے تین asserts دیں جو سب ناکام ہوں، اور
   پوری رپورٹ پڑھیں۔
3. `-prod` سے ایسا پروگرام بنائیں جس میں `assert` ہو اور تصدیق کریں کہ بائنری سے assert غائب ہے۔
4. `testdata/` فولڈر میں فکسچر فائل رکھیں، اور اسے کسی ٹیسٹ سے پڑھیں۔
