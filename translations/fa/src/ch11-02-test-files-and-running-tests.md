# فایل‌های تست و اجرای تست‌ها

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
