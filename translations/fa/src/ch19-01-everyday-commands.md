# فرمان‌های روزمره

سورس V را قالب‌بندی می‌کند. `v fmt` سورس قالب‌بندی‌شده را به خروجی استاندارد می‌نویسد، پس `-w` همان چیزی است که فایل را تغییر می‌دهد:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` و `-c` هر دو بررسی می‌کنند، `-c` سریع‌تر و `-verify` دقیق‌تر است. هنگام ذخیره `-w` چیزی است که می‌خواهید. برای اینکه یک بلوک کد دقیقاً همان‌طور که نوشته شده بماند، آن را بین `// vfmt off` و `// vfmt on` بپیچید.

به‌طور پیش‌فرض `v fmt` ماژول حذف‌شده `json` را هم به `json2` مهاجرت می‌دهد؛ برای دست نزدن به ایمپورت‌ها `-no-migrate-json2` را بدهید.

## v vet

ساختارهای مشکوک کد را گزارش می‌دهد. درباره درستی و شکل است، نه کامپایل، پس پیش از `v test` اجرایش کنید:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

لغزش‌های سبک مثل تورفتگی با فاصله را هم علامت می‌زند، که آن را به یک جفت چشم دوم ارزان روی فایلی تبدیل می‌کند که هنوز از `v fmt` عبور نکرده.

## v test

فایل‌های `_test.v` یک پوشه یا یک فایل را اجرا می‌کند:

```bash
v test .
v test mymodule/mymodule_test.v
```

توابع `test_` خودکار فراخوانی می‌شوند و `assert` داخلشان شکست را با موقعیتش ثبت می‌کند.

### اجرای یک تست خاص

`-run-only` یک الگوی glob می‌گیرد و فقط توابع `test_` که منطبق‌اند اجرا می‌شوند. فایلی بدون تابع منطبق رد می‌شود:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

glob ها `*` و `?` را پشتیبانی می‌کنند - عبارت منظم نیستند. یک غلط تایپی در الگو با هیچ چیز منطبق نمی‌شود و V هنوز موفقیت گزارش می‌کند، پس جمع را بررسی کنید.

### گزینه‌های بیشتر تست

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

## v doc

مستندات یک ماژول را از کامنت‌های مستنداتش تولید می‌کند. ماژول نام برده می‌شود، نه به آن اشاره:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` مستندات همه ماژول‌های کتابخانه استاندارد را یکجا رندر می‌کند. `-all` اعلان‌های خصوصی را شامل می‌شود، `-os cross` نمادهای هر پلتفرم را مستند می‌کند، و `-check-examples` مثال‌های کامنت‌های مستندات را بدون اجرا کامپایل می‌کند.
