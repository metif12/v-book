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

#### به‌روز ماندن: v up و v clean

`v up` کامپایلر V را از GitHub به‌روزرسانی می‌کند، سپس TinyCC همراه را برای به‌روزرسانی بررسی می‌کند و وقتی چیزی تغییر کرده کش‌های کهنه را پاک می‌کند:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

یک ساخت فایل اجرایی‌اش را کنار سورس‌ها می‌گذارد، به نام آن‌ها. `v clean` دقیقاً همان نام را حذف می‌کند و هیچ چیز دیگر:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

ساخت‌ها به‌طور پیش‌فرض به ازای هر ماژول کش می‌شوند: ماژول‌های تغییرنکرده اعلان‌های تجزیه‌شده و اشیاء بومی خود را دوباره استفاده می‌کنند، به همین دلیل دومین ساخت یک پروژه بسیار سریع‌تر است. `-nocache` آن را برای یک ساخت غیرفعال می‌کند و `v wipe-cache` وقتی شک دارید کش کهنه است حذفش می‌کند. (فلگ قدیمی `-usecache` رفته است: کش کردن به سادگی روشن است.)

## v doc

مستندات یک ماژول را از کامنت‌های مستنداتش تولید می‌کند. ماژول نام برده می‌شود، نه به آن اشاره:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` مستندات همه ماژول‌های کتابخانه استاندارد را یکجا رندر می‌کند. `-all` اعلان‌های خصوصی را شامل می‌شود، `-os cross` نمادهای هر پلتفرم را مستند می‌کند، و `-check-examples` مثال‌های کامنت‌های مستندات را بدون اجرا کامپایل می‌کند.
## خواندن کد از طریق کامپایلر

سه دستور به پرسش‌هایی درباره یک کدبیس بدون خواندن هر فایل پاسخ می‌دهند:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` بدون `-p` به جای چاپ، `site/main.json` می‌نویسد. `v where` یک نوع (`fn`، `struct`، `method`، `enum`، `const`، ...) و یک نام می‌گیرد و مگر `-mod main` آن را به پروژه محدود کند vlib را هم جستجو می‌کند. `v mod why` یک ماژول در هر خط چاپ می‌کند، از پروژه تا ماژولی که پرسیدید؛ برای ماژولی که چیزی ایمپورتش نمی‌کند می‌گوید همین، که همان مورد ارزش اقدام است.

## بهداشت پروژه

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` وقتی مستندات نیست با کد غیر صفر خارج می‌شود، که شکل CI است. `v check-md` مثال‌های V در یک فایل markdown را کامپایل می‌کند - همان ایده `tools/code_check.vsh` خود این کتاب - و بلوک‌های شکسته یا قالب‌بندی‌نشده را گزارش می‌دهد. `v bump` اولین خط شبیه نسخه در `v.mod` (یا فایل‌هایی که نام می‌برید) را پیدا و افزایش می‌دهد.

## تعبیه فایل‌ها

`v bin2v` فایل‌های دلخواه را به ثابت‌های V تبدیل می‌کند، تا برنامه بتواند تصاویر و فونت‌هایش را با خود حمل کند به جای خواندن از دیسک:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

فایل تولیدشده `logo_png` و `logo_png_len` را نگه می‌دارد (ثابت‌های خصوصی، پس آن را در ماژولی که استفاده‌شان می‌کند تولید کنید). بدون `-w` سورس به خروجی استاندارد می‌رود. برای یک فایل، `$embed_file('logo.png')` همان کار را در زمان کامپایل انجام می‌دهد.

## بررسی یک ساخت

`-check` یک فلگ ساخت است: هر تابع را اسکن، تجزیه و بررسی می‌کند بدون تولید باینری.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

پاسخ سریع به «آیا این هنوز کامپایل می‌شود» است، و همان چیزی است که ویرایشگر هنگام ذخیره اجرا می‌کند. خطاهایی را که فقط در کامپایل C یا لینک رخ می‌دهند نمی‌گیرد - برای آن به ساخت واقعی نیاز دارید.

## کامپایل متقابل

V می‌تواند از یک ماشین برای سیستم‌عامل‌ها و معماری‌های دیگر کد کامپایل کند:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[کامپایل متقابل و انتشار](ch18-cross-compilation-and-deployment.md) ساخت‌های تولیدی و خط لوله انتشار را پوشش می‌دهد.

