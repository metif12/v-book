# Test Files and Running Tests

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
