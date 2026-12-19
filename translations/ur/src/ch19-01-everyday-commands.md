# Everyday Commands

V سورس کوڈ کو فارمیٹ کرتا ہے۔ `v fmt` فارمیٹ شدہ سورس معیاری آؤٹ پٹ پر لکھتا ہے،
اس لیے فائل بدلنے والا `-w` ہے:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` اور `-c` دونوں جانچتے ہیں، `-c` ان میں تیز تر اور `-verify`
زیادہ درست۔ محفوظ کرنے پر آپ کو `-w` چاہیے۔ کوڈ کے کسی بلاک کو ویسا ہی چھوڑنے کے لیے
اسے `// vfmt off` اور `// vfmt on` میں لپیٹیں۔

ڈیفالٹ طور پر `v fmt` ہٹا دیے گئے `json` ماڈیول کو `json2` میں بھی منتقل کرتا ہے؛
امپورٹس کو ویسے ہی چھوڑنے کے لیے `-no-migrate-json2` دیں۔

## v vet

مشتبہ کوڈ ڈھانچے رپورٹ کرتا ہے۔ اس کا تعلق درستگی اور شکل سے ہے،
کمپائلیشن سے نہیں، اس لیے اسے `v test` سے پہلے چلائیں:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

یہ اسپیس انڈینٹیشن جیسی انداز کی چوکیاں بھی نشان زد کرتا ہے، جو اسے ایسی فائل پر سستا دوسرا جوڑا آنکھوں بنا دیتا ہے جو ابھی `v fmt` سے نہ گزری ہو۔

## v test

کسی ڈائریکٹری یا فائل کی `_test.v` فائلیں چلاتا ہے:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` فنکشنز خودکار طور پر بلائے جاتے ہیں، اور ان کے اندر `assert` ناکامی کو اس کے مقام کے ساتھ ریکارڈ کرتا ہے۔

### ایک مخصوص ٹیسٹ چلانا

`-run-only` گلوب پیٹرن لیتا ہے، اور صرف وہ `test_` فنکشنز چلتے ہیں جو مطابقت رکھیں۔
جس فائل میں کوئی مطابق فنکشن نہ ہو وہ چھوڑ دی جاتی ہے:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

گلوبس `*` اور `?` معاونت کرتے ہیں - وہ ریگولر اظہارات نہیں۔ پیٹرن میں ٹائپو کچھ
مطابقت نہیں رکھتا، اور V پھر بھی کامیابی رپورٹ کرتا ہے، اس لیے کل گنتی جانچیں۔

### مزید ٹیسٹ آپشنز

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

ماڈیول کی دستاویز اس کے ڈاک تبصروں سے بناتا ہے۔ ماڈیول کی طرف اشارہ نہیں، اس کا نام لیا جاتا ہے:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` ہر معیاری لائبریری ماڈیول کی دستاویز ایک ساتھ رینڈر کرتا ہے۔ `-all` نجی اعلانات شامل کرتا ہے، `-os cross` ہر
پلیٹ فارم کی علامات کی دستاویز بناتا ہے، اور `-check-examples` ڈاک
تبصروں کی مثالیں چلائے بغیر کمپائل کرتا ہے۔
