# باب ۱۹: ٹولنگ

`v` کمانڈ ایک ٹول چین ہے، صرف کمپائلر نہیں۔ یہ باب ان کمانڈز کا احاطہ کرتا ہے جن تک آپ واقعی پہنچیں گے، ہر ایک کیا کرتی ہے، اور کیا پرنٹ کرتی ہے۔

## بنیادی باتیں

### v fmt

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

### v vet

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

### v test

کسی ڈائریکٹری یا فائل کی `_test.v` فائلیں چلاتا ہے:

```bash
v test .
v test mymodule/mymodule_test.v
```

`test_` فنکشنز خودکار طور پر بلائے جاتے ہیں، اور ان کے اندر `assert` ناکامی کو اس کے مقام کے ساتھ ریکارڈ کرتا ہے۔

#### ایک مخصوص ٹیسٹ چلانا

`-run-only` گلوب پیٹرن لیتا ہے، اور صرف وہ `test_` فنکشنز چلتے ہیں جو مطابقت رکھیں۔
جس فائل میں کوئی مطابق فنکشن نہ ہو وہ چھوڑ دی جاتی ہے:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

گلوبس `*` اور `?` معاونت کرتے ہیں - وہ ریگولر اظہارات نہیں۔ پیٹرن میں ٹائپو کچھ
مطابقت نہیں رکھتا، اور V پھر بھی کامیابی رپورٹ کرتا ہے، اس لیے کل گنتی جانچیں۔

#### مزید ٹیسٹ آپشنز

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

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

## گہرا جائزہ

### کمپائلر کے ذریعے کوڈ پڑھنا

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

### کوریج

کوریج دو مرحلوں کا عمل ہے: `-coverage` کے ساتھ کمپائل کریں، چلائیں، پھر
کاؤنٹرز پڑھیں۔

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

رنز کے درمیان کوریج ڈائریکٹری حذف کریں: کاؤنٹرز جمع ہوتے رہتے ہیں، اس لیے پرانی
ایسی کوریج رپورٹ کرتی ہے جو اب موجود نہ ہو۔ کبھی `-no-skip-unused` درکار ہوتا ہے تاکہ ایسے فنکشنز بھی کمپائل ہوں اور گنے جائیں جو صرف ریفلیکشن سے پہنچتے ہوں۔

### کمپائلر کی خرابی چھوٹی کرنا

`v reduce` ناکام پروگرام کو سب سے چھوٹے سورس تک محدود کر دیتا ہے جو خرابی دوبارہ پیدا کرے:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` کے بغیر یہ صرف C کمپائلیشن کی خرابی ڈھونڈتا ہے، اس لیے چیکر کی خرابی کے لیے اس کا متن دینا پڑتا ہے۔ نتیجہ موجودہ فولڈر میں `rpdc_<file>.v` میں آتا ہے۔
اسے `v bug` کے ساتھ ملائیں، جو GitHub پر پہلے سے بھرا ہوا ایشو کھولتا ہے، تاکہ رپورٹ کم سے کم ریپروڈیوسر لے کر جائے، اس فائل کے بجائے جسے آپ اتفاقاً ایڈٹ کر رہے تھے۔

### پروجیکٹ کی صفائی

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

### فائلیں ایمبیڈ کرنا

`v bin2v` منمانی فائلوں کو V کانسٹنٹس میں بدلتا ہے، تاکہ پروگرام اپنی
تصاویر اور فونٹس ساتھ لے چلے، ڈسک سے پڑھنے کے بجائے:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

بنی ہوئی فائل `logo_png` اور `logo_png_len` رکھتی ہے (نجی کانسٹنٹس، اس لیے اسے اسی ماڈیول میں بنائیں جو انہیں استعمال کرے)۔ `-w` کے بغیر سورس
stdout پر جاتا ہے۔ ایک فائل کے لیے `$embed_file('logo.png')` کمپائل ٹائم پر یہی کرتا ہے۔

### وقت ناپنا اور دہرانا

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

جب آپ سوچیں کہ دو کمانڈز میں سے کون واقعی سستی ہے، `v time` جواب ہے۔ `v repeat` کمانڈ کئی بار چلا کر اوسط اور پھیلاؤ بتاتا ہے،
`-w` وارم اپ رنز، `-s` سیریز اور CI کے لیے `-m`/`-f` ریگریشن حدود کے ساتھ۔
`v retry` ناقابلِ بھروسہ نیٹ ورک کالز یا مصروف پورٹ کے لیے ہے؛ `-r` اور `-t` اس کی
حدود بدلتے ہیں، اور کمانڈ سے پہلے `--` اس کے اپنے فلیگز V کے پارسر سے دور رکھتا ہے۔

### کوڈنگ ایجنٹس سے بات: v mcp

V ایک Model Context Protocol سرور دیتا ہے جو خود کمپائلر کو ٹولز کے طور پر ظاہر کرتا ہے:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

یہ ٹولز وہ سوالات حل کرتے ہیں جو صرف کمپائلر جواب دے سکتا ہے: فائل کیا اعلان کرتی ہے
(`v_symbols`)، کوئی علامت کہاں استعمال ہوتی ہے (`v_references`)، کوڈ ٹائپ چیک ہوتا ہے یا نہیں
(`v_check`)، کسی stdlib فنکشن کا سگنیچر کیا ہے (`v_stdlib_doc`)، نیز
فارمیٹر، رینیم اور گارڈڈ ایڈٹ ٹولز۔ `v mcp serve --read-only` لکھنے والے ٹولز میں سے کوئی رجسٹر نہیں کرتا، اور `v mcp install --print` اندراج لکھے بغیر دکھاتا ہے۔ جن کلائنٹس کو یہ جانتا ہے: opencode، claude-code، cursor، vscode، zed اور gemini۔

### کمپائلر کے ساتھ آئی ہنر

کمپائلر عام کاموں کے لیے مختصر ہدایات کے مجموعے بھی رکھتا ہے - ایجنٹ ہنر:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### بلڈ کی جانچ

`-check` ایک بلڈ فلیگ ہے: یہ ہر فنکشن کو اسکین، پارس اور چیک کرتا ہے بغیر
بائنری بنائے۔

```bash
v -check .          # the whole project
v -check main.v     # one file
```

یہ "کیا یہ اب بھی کمپائل ہوتا ہے" کا تیز جواب ہے، اور یہی ایڈیٹر محفوظ کرنے پر چلاتا ہے۔
یہ وہ خرابیاں نہیں پکڑتا جو صرف C کمپائلیشن یا
لنکنگ میں آئیں - اس کے لیے حقیقی بلڈ چاہیے۔

### کراس کمپائلیشن

V ایک مشین سے دوسرے آپریٹنگ سسٹمز اور آرکیٹیکچرز کے لیے کوڈ کمپائل کر سکتا ہے:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[کراس کمپائلیشن اور تعیناتی](ch21-cross-compilation-and-deployment.md)
پروڈکشن بلڈز اور ریلیز پائپ لائن کا احاطہ کرتا ہے۔

### پروفائلنگ

پروفائلنگ کمانڈ کے بجائے بلڈ فلیگ ہے۔ `-profile` پروگرام کو ساز سے لیس کرتا ہے، اختتام پر پروفائل لکھتا ہے، اور `-prof` مختصر ہجے ہے:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

رپورٹ میں پانچ کالم ہیں: کال گنتی، کل وقت، خصوصی وقت، اوسط
وقت، اور فنکشن کا نام۔ خصوصی وقت کا کالم ہی دکھاتا ہے کہ پروگرام اصل میں کہاں وقت خرچ کرتا ہے، اور اسی پر ترتیب دینا چاہیے:

```bash
sort -n -k3 profile.txt | tail
```

مفید ساتھی:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

فوری پیمائش کے لیے پروگرام کے اندر اسٹاپ واچ اکثر کافی ہوتی ہے -
[کارکردگی اور بینچ مارکنگ](ch22-performance-and-benchmarking.md) میں یہ پیٹرن ہے۔

### تشخیص: v doctor اور v env

`v doctor` وہ تفصیلات پرنٹ کرتا ہے جو بگ رپورٹ کو چاہیے: کمپائلر ورژن، git
کی حالت، ماحول، اور اسے ملی C ٹول چین۔ یہ اس `vlib` کو بھی نشان زد کرتا ہے
جو `v` ایگزیکیوٹیبل کا نہ ہو، یا ایسا چیک آؤٹ جو اس کمٹ پر نہ ہو جس سے V بنا تھا۔

```bash
v doctor
```

`v env` وہ سیٹنگز پرنٹ کرتا ہے جو کمپائلر استعمال کرتا ہے، ایک فی لائن، اس قدر کے ساتھ
جس پر V واپس جاتا جب متغیر سیٹ نہ ہو - `VEXE`، `VROOT`، `VOS`،
`VARCH`، `VMODULES`، `VTMP`۔ ایک نام صرف اس کی قدر دیتا ہے، جو شیل سبسٹیٹیوشن چاہتا ہے، اور `-json` سب کو ایک آبجیکٹ کے طور پر دیتا ہے:

```bash
v env
v env VMODULES
v env -json
```

### ساتھ رہنا: v up اور v clean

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

## پیکجز اور ٹولز

ماڈیولز [VPM](https://vpm.url4e.com) سے `~/.vmodules` میں انسٹال ہوتے ہیں:

```bash
v install mymodule
v install --local mymodule              # into the project instead
v list                                  # what is installed
v outdated                              # what has an update
v update mymodule                       # update one
v upgrade                               # update everything
v remove mymodule                       # uninstall
v search mymodule                       # search the registry
v show mymodule                         # details of a published module
v mod why mymodule                      # why a module is in the build graph
```

پروجیکٹ کے لیے حل شدہ ڈیپنڈنسیز `v.mod.lock` میں ریکارڈ ہوتی ہیں، اور
`v install --locked` انہیں مختلف طور پر حل کرنے سے انکار کرتا ہے۔

`v link` موجودہ پروجیکٹ کو `~/.vmodules` میں سم لنک کرتا ہے، اسی طرح آپ
ایک ماڈیول ڈویلپ اور ایک ساتھ استعمال کرتے ہیں۔ `v unlink` اسے واپس لے لیتا ہے۔

`v tool NAME` نام سے ایک ٹول ماڈیول بنا کر چلاتا ہے، جیسے امپورٹ اسے حل کرتا -
کوئی راستہ یاد رکھنے کی ضرورت نہیں:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## عام غلطیاں

| غلطی | کیا ہوتا ہے | حل |
|---|---|---|
| `v fmt` چلا کر فائل بدلنے کی توقع | فارمیٹ شدہ سورس پرنٹ ہوتا ہے | `v fmt -w` استعمال کریں |
| `v fmt -c` کو تنہا CI گیٹ بنانا | یہ `-verify` سے تیز مگر کم درست ہے | CI میں `-verify` استعمال کریں |
| `-run-only` میں ٹائپو | کچھ مطابقت نہیں، اور V 0 ٹیسٹس کے ساتھ کامیابی رپورٹ کرتا ہے | پیٹرن اور کل گنتی جانچیں |
| یہ توقع کہ `v -check` C خرابیاں پکڑے گا | صرف V کوڈ پارس اور چیک ہوتا ہے | حقیقی بلڈ بھی کریں |
| CI پائپ لائن کے اندر `v up` | یہ بلڈ کے نیچے کمپائلر بدل دیتا ہے | ورژن پن کریں |
| بگ رپورٹ میں `v doctor` کو اختیاری سمجھنا | یہ vlib/کمپائلر عدم مطابقت کی وارننگز رکھتا ہے | پورا پیسٹ کریں |
| اسکرپٹ میں `v watch` چلانا | یہ چلتا رہتا ہے اور ہر تبدیلی پر دوبارہ چلتا ہے | اسے ٹرمینل میں چلائیں |
| کوریج ڈائریکٹری دوبارہ استعمال کرنا | کاؤنٹرز جمع ہوتے ہیں، اس لیے رپورٹ پرانی ہوتی ہے | رنز کے درمیان اسے حذف کریں |

## حوالہ

| کمانڈ | کس کا جواب |
|---|---|
| `v fmt` | کیا سورس فارمیٹ شدہ ہے؟ (`-w`، `-diff`، `-l`، `-verify`، `-c`) |
| `v vet` | کیا کچھ مشتبہ لگتا ہے؟ (`-W`، `-F`، `-I`، `-r`، `-p`) |
| `v test` | کیا ٹیسٹ پاس ہوتے ہیں؟ (`-run-only`، `-stats`، `VTEST_ONLY`) |
| `v doc` | یہ ماڈیول کیا دستاویز کرتا ہے؟ (`-all`، `-f`، `-o`، `-os cross`) |
| `v ast` | اس فائل کی شکل کیا ہے؟ (stdout پر JSON کے لیے `-p`) |
| `v where` | یہ علامت کہاں اعلان ہوئی؟ (`-mod`، `-dir`، `-vis`) |
| `v mod why` | اس ماڈیول کو کون امپورٹ کرتا ہے؟ |
| `v reduce` | سب سے چھوٹا سورس کیا ہے جو اب بھی ناکام ہو؟ |
| `v cover` | ٹیسٹ رن نے کیا چلایا؟ (`-H`، `--uncovered`، `--lcov`) |
| `v missdoc` | کن عوامی فنکشنز کے پاس ڈاک تبصرہ نہیں؟ (`-p`، `--verify`) |
| `v check-md` | کیا اس Markdown کے V بلاکس کمپائل ہوتے ہیں؟ |
| `v bump` | `v.mod` کا ورژن آگے بڑھائیں (`--patch`، `--minor`، `--major`) |
| `v bin2v` | ان فائلوں کو V کانسٹنٹس کے طور پر ایمبیڈ کریں |
| `v time`، `v repeat`، `v retry` | کتنا وقت لگتا ہے، اور کیا یہ ناقابلِ بھروسہ ہے؟ |
| `v mcp` | کوڈنگ ایجنٹ اس کمپائلر سے کیسے بات کرتا ہے؟ (`serve`، `tools`، `install`) |
| `v skills` | یہ کمپائلر کون سے ایجنٹ ہنر دیتا ہے؟ (`list`، `add`، `update`) |
| `v -check` | کیا V کوڈ اب بھی کمپائل ہوتا ہے؟ |
| `v -profile` | پروگرام اپنا وقت کہاں گزارتا ہے؟ |
| `v doctor`، `v env` | یہ انسٹالیشن کیا کر رہی ہے؟ |
| `v up`، `v clean` | کمپائلر اپ ڈیٹ کریں، بلڈ کے باقیات ہٹائیں |
| `v install`، `v list`، `v outdated`، `v update`، `v upgrade`، `v remove` | پیکج مینجمنٹ |
| `v link`، `v unlink` | مقامی چیک آؤٹ کو انسٹال شدہ ماڈیول کی طرح استعمال کریں |
| `v tool` | نام سے ٹول ماڈیول چلائیں |

## مشقیں

1. کسی پروجیکٹ میں `v fmt -l .` چلائیں، فہرست کی ایک فائل `-w` سے فارمیٹ کریں، اور تصدیق کریں کہ وہ فہرست سے غائب ہو جاتی ہے۔
2. دو `test_` فنکشنز شامل کریں، ایک کو ناکام کریں، اور `-run-only` سے صرف دوسرا چلائیں۔
3. ایک چھوٹا پروگرام `-profile profile.txt` کے ساتھ کمپائل کریں، پھر رپورٹ کو خصوصی وقت کے مطابق ترتیب دیں اور سب سے سست فنکشن کا نام بتائیں۔

## اگلا

[باب ۲۰: حتمی پروجیکٹ: ویب ایپلیکیشن](ch20-final-project.md)
