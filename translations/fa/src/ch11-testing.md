# فصل ۱۱: تست‌نویسی

فریم‌ورک تست V توکار است: یک فایل `_test.v`، توابعی که با `test_` شروع می‌شوند، و یک دستور. اجراکننده تستی برای نصب نیست، کتابخانه assertی برای انتخاب نیست، و test doubleی برای سیم‌کشی نیست.

## شکل یک تست

یک تست در فایلی زندگی می‌کند که نامش به `_test.v` ختم می‌شود، در تابعی که نامش با `test_` شروع می‌شود:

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

فایل، یا پوشه را اجرا کنید:

```bash
v math_test.v
v test .
```

فایل `_test.v` به عنوان برنامه مستقل خودش کامپایل می‌شود، بنابراین اصلاً بر ساخت معمولی اثر ندارد. `v test .` درخت پوشه را می‌پیماید و هر فایل `_test.v` زیر آن را اجرا می‌کند.

## assert چه چاپ می‌کند

یک `assert` بررسی می‌کند که عبارت آن درست است، و وقتی شکست بخورد برنامه متوقف می‌شود. مقادیر هر طرف مقایسه چاپ می‌شوند، بنابراین مقدار غیرمنتظره خودش را نام می‌برد:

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

این موفق می‌شود. assert شکست‌خورده عبارت، هر دو مقدار و پیام شما را گزارش می‌دهد. برای `assert i < 1, 'assertion failed for i: ${i}'` با `i = 1`:

```console
FAIL: fn main.main: assert i < 1, 'assertion failed for i: ${i}'
   left value: i = 1
  right value: 1
      message: assertion failed for i: 1
V panic: Assertion failed...
```

پیام هر عبارت رشته‌ای است، پس می‌تواند متغیر حلقه را درون‌یابی کند.

## فایل‌های تست با جزئیات

یک فایل تست معمولاً همان ماژول کدی که تست می‌کند را اعلان می‌کند، تا بتواند توابع خصوصی را صدا بزند:

```v ignore
// math_test.v
module main

fn test_add() {
    assert add(2, 3) == 5
}
```

دو تابع دور کل مجموعه اجرا می‌شوند: `testsuite_begin` پیش از اولین تست و `testsuite_end` بعد از آخرین - جای باز کردن یک fixture مشترک و بستن دوباره آن.

تابع تست می‌تواند خطا برگرداند. اگر خطا از تابع منتشر شود، تست شکست می‌خورد، که تست مسیر شکست را بدون assert کردن روی نوع خطا ممکن می‌کند:

```v ignore
// suite_test.v
module main

import os

fn test_reads_fixture() ! {
    content := os.read_file('testdata/input.txt')!
    assert content.len > 0
}
```

پوشه‌ای به نام `testdata` کنار فایل‌های `_test.v` شما توسط اجراکننده تست نادیده گرفته می‌شود، بنابراین می‌تواند fixture نگه دارد: فایل‌های متنی برای تجزیه، سورس‌های V که عمداً شکسته‌اند و هر چیز دیگری که یک تست باید بخواند. `@VEXE` مسیر کامپایلر را نگه می‌دارد، بنابراین یک تست می‌تواند زنجیره ابزاری که زیر آن اجرا می‌شود را پیدا کند:

```v ignore
import os

fn test_compiler_exists() {
    assert os.exists(@VEXE)
}
```

## اجرای زیرمجموعه‌ای

```bash
v test .                          # everything below this folder
v test math_test.v                # one file
v -stats test .                   # per-test timing and assertion counts
v test . -run-only test_add       # only the matching glob pattern
```

`-run-only` فهرستی جداشده با ویرگول از الگوهای glob می‌گیرد. بدون نویسه عام، الگو دقیقاً یک نام تست را تطبیق می‌دهد؛ `test_add*` هم `test_add` و هم `test_add_negative` را تطبیق می‌دهد. فایل `_test.v` بدون تابع منطبق کاملاً رد می‌شود.

`-stats` هر تست را با نام، زمانش و تعداد assertهایی که زده گزارش می‌دهد:

```console
OK    [1/3]     0.000 ms     1 assert | main.test_add()
OK    [2/3]     0.000 ms     1 assert | main.test_add_negative()
FAIL  [3/3]     0.000 ms     1 assert | main.test_fails_on_purpose()
```

## عمیق‌تر

**assert ها می‌توانند ادامه دهند.** هنگام نمونه‌سازی اولیه، assertی که متوقف می‌کند همه چیز بعد از اولین شکست را پنهان می‌کند. تابع را با `@[assert_continues]` علامت بزنید تا هر assert شکست‌خورده چاپ شود و تابع ادامه دهد:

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

اجرای شکست‌خورده هر assert را گزارش می‌دهد به جای توقف در اولی:

```console
FAIL: fn main.check: assert values.len > 2
   left value: values.len = 2
  right value: 2
FAIL: fn main.check: assert values[0] == 0
   left value: values[0] = 1
  right value: 0
```

این ویژگی در توابع تست هم کار می‌کند: تست شکست‌خورده با آن هر assert شکست‌خورده را گزارش می‌دهد، نه فقط اولی را.

**assert ها از ساخت‌های تولیدی ناپدید می‌شوند.** هر `assert` وقتی برنامه با `-prod` کامپایل شود حذف می‌شود. assert ها یک ناوردا را در طول توسعه مستند می‌کنند؛ لایه اعتبارسنجی نیستند. برنامه‌ای که برای رد کردن ورودی بد به یک assert تکیه کند در تولید چنین بررسی‌ای ندارد.

**`-stats` assert ها را به ازای هر تست می‌شمارد.** تعداد در گزارش تعداد assertهایی است که در آن تابع اجرا شدند، که راهی سریع برای یافتن تستی است که زودتر return می‌کند.

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| فایلی که `_test.v` نام ندارد | `v test` نادیده‌اش می‌گیرد | به `name_test.v` تغییر نام دهید |
| تابعی که `test_` نام ندارد | اجرا نمی‌شود | پیشوند `test_` بگذارید |
| `v -assert continues` | گزینه ناشناخته | از `@[assert_continues]` استفاده کنید |
| تکیه بر assert در تولید | `-prod` آن را حذف می‌کند | صریح اعتبارسنجی کنید |
| تستی که تصادفاً خطا برمی‌گرداند | تست با «failed propagation» شکست می‌خورد | مدیریتش کنید، یا روی آن assert کنید |
| assertی بدون پیام | گزارش فقط عبارت را نشان می‌دهد | `, 'context ${x}'` را اضافه کنید |

## مرجع

| شکل | معنی |
|---|---|
| `_test.v` | پسوندی که یک فایل تست را علامت می‌زند |
| `fn test_name()` | یک تابع تست |
| `assert cond, 'message'` | بررسی، توقف در صورت شکست |
| `@[assert_continues]` | گزارش هر شکست و ادامه |
| `testsuite_begin` / `testsuite_end` | اجرا پیش/پس از مجموعه |
| `testdata/` | پوشه fixture که اجراکننده نادیده می‌گیرد |
| `@VEXE` | مسیر کامپایلر V |
| `v test .` | اجرای همه تست‌های زیر یک پوشه |
| `v test file_test.v` | اجرای یک فایل تست |
| `v -stats test .` | زمان هر تست و تعداد assert |
| `v test . -run-only PAT` | اجرای فقط تست‌های منطبق |
| `-prod` | همه assert ها را حذف می‌کند |

## تمرین‌ها

1. برای تابعی که قبلاً نوشتید یک فایل `_test.v` بنویسید، با یک تست برای مسیر موفقیت و یکی برای مسیر شکست.
2. یک تابع تست را `@[assert_continues]` علامت بزنید، سه assert که همه شکست می‌خورند به آن بدهید و کل گزارش را بخوانید.
3. یک `testdata/` با فایل fixture اضافه کنید و آن را از یک تست بخوانید.
