# روزمرہ کمانڈز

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

#### ساتھ رہنا: v up اور v clean

`v up` V کمپائلر کو GitHub سے اپ ڈیٹ کرتا ہے، پھر شامل TinyCC کی اپ ڈیٹس جانچتا ہے اور کچھ بدلنے پر پرانے کیشے صاف کرتا ہے:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

بلڈ اپنا ایگزیکیوٹیبل سورسز کے ساتھ چھوڑتا ہے، انہی کے نام پر۔ `v clean`
بالکل وہی نام ہٹاتا ہے، اور کچھ نہیں:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

بلڈز ڈیفالٹ طور پر فی ماڈیول کیشے ہوتے ہیں: غیر تبدیل شدہ ماڈیولز اپنے پارس شدہ اعلانات اور نیٹو آبجیکٹس دوبارہ استعمال کرتے ہیں، اسی لیے کسی پروجیکٹ کا دوسرا بلڈ کہیں زیادہ تیز ہوتا ہے۔ `-nocache` ایک بلڈ کے لیے یہ بند کرتا ہے، اور جب آپ کو شبہ ہو کہ کیشہ پرانا ہے تو `v wipe-cache` اسے حذف کرتا ہے۔ (پرانہ `-usecache` فلیگ ختم ہو گیا ہے: کیشنگ بس چالو ہے۔)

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
## کمپائلر کے ذریعے کوڈ پڑھنا

تین کمانڈز ہر فائل پڑھے بغیر کوڈ بیس کے بارے میں سوالات کا جواب دیتی ہیں:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` بغیر `-p` پرنٹ کرنے کے بجائے `site/main.json` لکھتا ہے۔ `v where`
ایک قسم (`fn`، `struct`، `method`، `enum`، `const`، ...) اور نام لیتا ہے، اور
vlib میں بھی تلاش کرتا ہے، جب تک `-mod main` اسے پروجیکٹ تک نہ رکھے۔ `v mod why`
ایک ماڈیول فی لائن پرنٹ کرتا ہے، پروجیکٹ سے اس تک جس کے بارے میں پوچھا؛
ایسے ماڈیول کے لیے جسے کچھ امپورٹ نہیں کرتا، یہ یہی کہتا ہے، اور یہی صورت عمل کی حقدار ہے۔

## پروجیکٹ کی صفائی

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` دستاویز غائب ہونے پر غیر صفر کے ساتھ ختم ہوتا ہے، جو CI کی شکل ہے۔ `v check-md` مارک ڈاؤن فائل میں V مثالیں کمپائل کرتا ہے - وہی خیال
جو اس کتاب کا اپنا `tools/code_check.vsh` ہے - اور ٹوٹے ہوئے یا
غیر فارمیٹ شدہ بلاکس رپورٹ کرتا ہے۔ `v bump` `v.mod` میں پہلی ورژن جیسی لائن ڈھونڈ کر اسے
بڑھا دیتا ہے (یا آپ کی دی گئی فائلوں میں)۔

## فائلیں ایمبیڈ کرنا

`v bin2v` منمانی فائلوں کو V کانسٹنٹس میں بدلتا ہے، تاکہ پروگرام اپنی
تصاویر اور فونٹس ساتھ لے چلے، ڈسک سے پڑھنے کے بجائے:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

بنی ہوئی فائل `logo_png` اور `logo_png_len` رکھتی ہے (نجی کانسٹنٹس، اس لیے اسے اسی ماڈیول میں بنائیں جو انہیں استعمال کرے)۔ `-w` کے بغیر سورس
stdout پر جاتا ہے۔ ایک فائل کے لیے `$embed_file('logo.png')` کمپائل ٹائم پر یہی کرتا ہے۔

## بلڈ کی جانچ

`-check` ایک بلڈ فلیگ ہے: یہ ہر فنکشن کو اسکین، پارس اور چیک کرتا ہے بغیر
بائنری بنائے۔

```bash
v -check .          # the whole project
v -check main.v     # one file
```

یہ "کیا یہ اب بھی کمپائل ہوتا ہے" کا تیز جواب ہے، اور یہی ایڈیٹر محفوظ کرنے پر چلاتا ہے۔
یہ وہ خرابیاں نہیں پکڑتا جو صرف C کمپائلیشن یا
لنکنگ میں آئیں - اس کے لیے حقیقی بلڈ چاہیے۔

## کراس کمپائلیشن

V ایک مشین سے دوسرے آپریٹنگ سسٹمز اور آرکیٹیکچرز کے لیے کوڈ کمپائل کر سکتا ہے:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[کراس کمپائلیشن اور تعیناتی](ch18-cross-compilation-and-deployment.md)
پروڈکشن بلڈز اور ریلیز پائپ لائن کا احاطہ کرتا ہے۔

