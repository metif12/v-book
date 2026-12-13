# فصل ۱۹: ابزارها

دستور `v` یک زنجیره ابزار است، نه فقط یک کامپایلر. این فصل دستورهایی را پوشش می‌دهد که واقعاً به آن‌ها دست می‌برید، هر کدام چه می‌کند و چه چاپ می‌کند.

## مبانی

### v fmt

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

### v vet

ساختارهای مشکوک کد را گزارش می‌دهد. درباره درستی و شکل است، نه کامپایل، پس پیش از `v test` اجرایش کنید:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

لغزش‌های سبک مثل تورفتگی با فاصله را هم علامت می‌زند، که آن را به یک جفت چشم دوم ارزان روی فایلی تبدیل می‌کند که هنوز از `v fmt` عبور نکرده.

### v test

فایل‌های `_test.v` یک پوشه یا یک فایل را اجرا می‌کند:

```bash
v test .
v test mymodule/mymodule_test.v
```

توابع `test_` خودکار فراخوانی می‌شوند و `assert` داخلشان شکست را با موقعیتش ثبت می‌کند.

#### اجرای یک تست خاص

`-run-only` یک الگوی glob می‌گیرد و فقط توابع `test_` که منطبق‌اند اجرا می‌شوند. فایلی بدون تابع منطبق رد می‌شود:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

glob ها `*` و `?` را پشتیبانی می‌کنند - عبارت منظم نیستند. یک غلط تایپی در الگو با هیچ چیز منطبق نمی‌شود و V هنوز موفقیت گزارش می‌کند، پس جمع را بررسی کنید.

#### گزینه‌های بیشتر تست

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

مستندات یک ماژول را از کامنت‌های مستنداتش تولید می‌کند. ماژول نام برده می‌شود، نه به آن اشاره:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` مستندات همه ماژول‌های کتابخانه استاندارد را یکجا رندر می‌کند. `-all` اعلان‌های خصوصی را شامل می‌شود، `-os cross` نمادهای هر پلتفرم را مستند می‌کند، و `-check-examples` مثال‌های کامنت‌های مستندات را بدون اجرا کامپایل می‌کند.

## عمیق‌تر

### خواندن کد از طریق کامپایلر

سه دستور به پرسش‌هایی درباره یک کدبیس بدون خواندن هر فایل پاسخ می‌دهند:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` بدون `-p` به جای چاپ، `site/main.json` می‌نویسد. `v where` یک نوع (`fn`، `struct`، `method`، `enum`، `const`، ...) و یک نام می‌گیرد و مگر `-mod main` آن را به پروژه محدود کند vlib را هم جستجو می‌کند. `v mod why` یک ماژول در هر خط چاپ می‌کند، از پروژه تا ماژولی که پرسیدید؛ برای ماژولی که چیزی ایمپورتش نمی‌کند می‌گوید همین، که همان مورد ارزش اقدام است.

### پوشش

پوشش فرایندی دو مرحله‌ای است: با `-coverage` کامپایل کنید، اجرا کنید، سپس شمارنده‌ها را بخوانید.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

پوشه پوشش را بین اجراها حذف کنید: شمارنده‌ها ضمیمه می‌شوند، پس پوشه‌ای کهنه پوششی را گزارش می‌کند که دیگر وجود ندارد. `-no-skip-unused` گاهی لازم است تا توابعی که فقط از طریق بازتاب قابل دسترسی‌اند کامپایل و شمرده شوند.

### کوچک کردن خطای کامپایلر

`v reduce` برنامه شکست‌خورده را به کوچک‌ترین سورسی که هنوز خطا را بازتولید می‌کند کاهش می‌دهد:

```bash
v reduce -m 'unknown function' bad.v
```

بدون `-m` فقط دنبال خطای کامپایل C می‌گردد، پس خطای یک بررسی‌کننده متنش را لازم دارد. نتیجه در `rpdc_<file>.v` در پوشه جاری می‌نشیند. با `v bug` جفتش کنید، که یک issue پیش‌پرشده در GitHub باز می‌کند، تا گزارش به جای فایلی که تصادفاً در حال ویرایشش بودید یک بازتولیدکننده کمینه داشته باشد.

### بهداشت پروژه

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` وقتی مستندات نیست با کد غیر صفر خارج می‌شود، که شکل CI است. `v check-md` مثال‌های V در یک فایل markdown را کامپایل می‌کند - همان ایده `tools/code_check.vsh` خود این کتاب - و بلوک‌های شکسته یا قالب‌بندی‌نشده را گزارش می‌دهد. `v bump` اولین خط شبیه نسخه در `v.mod` (یا فایل‌هایی که نام می‌برید) را پیدا و افزایش می‌دهد.

### تعبیه فایل‌ها

`v bin2v` فایل‌های دلخواه را به ثابت‌های V تبدیل می‌کند، تا برنامه بتواند تصاویر و فونت‌هایش را با خود حمل کند به جای خواندن از دیسک:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

فایل تولیدشده `logo_png` و `logo_png_len` را نگه می‌دارد (ثابت‌های خصوصی، پس آن را در ماژولی که استفاده‌شان می‌کند تولید کنید). بدون `-w` سورس به خروجی استاندارد می‌رود. برای یک فایل، `$embed_file('logo.png')` همان کار را در زمان کامپایل انجام می‌دهد.

### زمان‌گیری و تکرار

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` پاسخ است وقتی می‌پرسید کدام‌یک از دو دستور واقعاً ارزان‌تر است. `v repeat` یک دستور را چند بار اجرا می‌کند و میانگین و پراکندگی گزارش می‌دهد، با اجراهای گرم‌کردن `-w`، سری‌های `-s` و حدهای رگرسیون `-m`/`-f` برای CI. `v retry` برای فراخوانی‌های شبکه ناپایدار یا پورت شلوغ است؛ `-r` و `-t` حدهایش را تغییر می‌دهند، و `--` پیش از دستور فلگ‌های خودش را از تجزیه‌کننده V بیرون نگه می‌دارد.

### صحبت با عامل‌های کدنویسی: v mcp

V یک سرور Model Context Protocol دارد که خود کامپایلر را به عنوان ابزار در معرض می‌گذارد:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

ابزارها به پرسش‌هایی پاسخ می‌دهند که فقط کامپایلر می‌تواند: یک فایل چه اعلان می‌کند (`v_symbols`)، یک نماد کجا استفاده می‌شود (`v_references`)، آیا کد از نظر نوع درست است (`v_check`)، امضای یک تابع کتابخانه استاندارد چیست (`v_stdlib_doc`)، به علاوه ابزارهای قالب‌بند، تغییر نام و ویرایش گارددار. `v mcp serve --read-only` هیچ‌کدام از ابزارهای نوشتن را ثبت نمی‌کند، و `v mcp install --print` ورودی را بدون نوشتن نشان می‌دهد. کلاینت‌هایی که می‌شناسد: opencode، claude-code، cursor، vscode، zed و gemini.

### مهارت‌های همراه کامپایلر

کامپایلر مهارت‌های عامل را هم حمل می‌کند - مجموعه‌های دستور کوتاه برای کارهای رایج:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### بررسی یک ساخت

`-check` یک فلگ ساخت است: هر تابع را اسکن، تجزیه و بررسی می‌کند بدون تولید باینری.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

پاسخ سریع به «آیا این هنوز کامپایل می‌شود» است، و همان چیزی است که ویرایشگر هنگام ذخیره اجرا می‌کند. خطاهایی را که فقط در کامپایل C یا لینک رخ می‌دهند نمی‌گیرد - برای آن به ساخت واقعی نیاز دارید.

### کامپایل متقابل

V می‌تواند از یک ماشین برای سیستم‌عامل‌ها و معماری‌های دیگر کد کامپایل کند:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[کامپایل متقابل و انتشار](ch21-cross-compilation-and-deployment.md) ساخت‌های تولیدی و خط لوله انتشار را پوشش می‌دهد.

### پروفایلینگ

پروفایلینگ یک فلگ ساخت است نه یک دستور. `-profile` برنامه را ابزارگذاری می‌کند، هنگام خروج یک پروفایل می‌نویسد، و `-prof` نوشتار کوتاه‌تر است:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

گزارش پنج ستون دارد: تعداد فراخوانی، زمان کل، زمان انحصاری، زمان میانگین و نام تابع. ستون زمان انحصاری همان چیزی است که نشان می‌دهد برنامه واقعاً وقتش را کجا می‌گذراند، و همان ستونی است که باید بر اساسش مرتب کنید:

```bash
sort -n -k3 profile.txt | tail
```

همراهان مفید:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

برای اندازه‌گیری سریع، یک کرنومتر داخل برنامه اغلب کافی است - [کارایی و بنچمارک](ch22-performance-and-benchmarking.md) الگو را دارد.

### تشخیص: v doctor و v env

`v doctor` جزئیاتی که یک گزارش باگ لازم دارد را چاپ می‌کند: نسخه کامپایلر، وضعیت git، محیط، و زنجیره ابزار C که پیدا کرده. همچنین `vlib`ی که به فایل اجرایی `v` تعلق ندارد، یا checkoutی که روی کامیت ساخت V نیست را علامت می‌زند.

```bash
v doctor
```

`v env` تنظیماتی که کامپایلر استفاده می‌کند را چاپ می‌کند، یکی در هر خط، با مقداری که V وقتی متغیری تنظیم نشده به آن برمی‌گردد - `VEXE`، `VROOT`، `VOS`، `VARCH`، `VMODULES`، `VTMP`. یک نام فقط مقدارش را می‌دهد، که چیزی است جایگزینی شل می‌خواهد، و `-json` همه را به صورت یک شیء می‌دهد:

```bash
v env
v env VMODULES
v env -json
```

### به‌روز ماندن: v up و v clean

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

## بسته‌ها و ابزارها

ماژول‌ها از [VPM](https://vpm.url4e.com) در `~/.vmodules` نصب می‌شوند:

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

وابستگی‌های حل‌شده برای یک پروژه در `v.mod.lock` ثبت می‌شوند و `v install --locked` از حل متفاوت آن‌ها امتناع می‌کند.

`v link` پروژه جاری را در `~/.vmodules` سیم‌لینک می‌کند، که روش توسعه همزمان یک ماژول و استفاده از آن است. `v unlink` آن را برمی‌گرداند.

`v tool NAME` یک ماژول ابزار را با نامش می‌سازد و اجرا می‌کند، همان‌طور که یک ایمپورت حلش می‌کرد - بدون مسیری برای به یاد سپردن:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## اشتباهات رایج

| اشتباه | چه اتفاقی می‌افتد | اصلاح |
|---|---|---|
| اجرای `v fmt` و انتظار تغییر فایل | سورس قالب‌بندی‌شده چاپ می‌شود | از `v fmt -w` استفاده کنید |
| استفاده از `v fmt -c` به عنوان تنها دروازه CI | سریع‌تر اما کم‌دقت‌تر از `-verify` است | در CI از `-verify` استفاده کنید |
| غلط تایپی در `-run-only` | هیچ چیزی منطبق نمی‌شود و V با ۰ تست موفقیت گزارش می‌کند | الگو و جمع را بررسی کنید |
| انتظار اینکه `v -check` خطاهای C را بگیرد | فقط کد V تجزیه و بررسی می‌شود | یک ساخت واقعی هم انجام دهید |
| `v up` داخل خط لوله CI | کامپایلر را زیر ساخت تغییر می‌دهد | یک نسخه را پین کنید |
| خواندن `v doctor` به عنوان اختیاری در گزارش باگ | هشدارهای ناسازگاری vlib/کامپایلر را دارد | کاملش را بچسبانید |
| اجرای `v watch` در یک اسکریپت | در حال اجرا می‌ماند و با هر تغییر دوباره اجرا می‌شود | آن را در ترمینال اجرا کنید |
| استفاده دوباره از پوشه پوشش | شمارنده‌ها ضمیمه می‌شوند، پس گزارش کهنه است | بین اجراها حذفش کنید |

## مرجع

| دستور | به چه پرسشی پاسخ می‌دهد |
|---|---|
| `v fmt` | آیا سورس قالب‌بندی شده است؟ (`-w`، `-diff`، `-l`، `-verify`، `-c`) |
| `v vet` | آیا چیزی مشکوک به نظر می‌رسد؟ (`-W`، `-F`، `-I`، `-r`، `-p`) |
| `v test` | آیا تست‌ها پاس می‌شوند؟ (`-run-only`، `-stats`، `VTEST_ONLY`) |
| `v doc` | این ماژول چه چیزی را مستند می‌کند؟ (`-all`، `-f`، `-o`، `-os cross`) |
| `v ast` | شکل این فایل چیست؟ (`-p` برای JSON روی خروجی استاندارد) |
| `v where` | این نماد کجا اعلان شده است؟ (`-mod`، `-dir`، `-vis`) |
| `v mod why` | چه چیزی این ماژول را ایمپورت می‌کند؟ |
| `v reduce` | کوچک‌ترین سورسی که هنوز شکست می‌خورد چیست؟ |
| `v cover` | اجرای تست چه چیزی را اجرا کرد؟ (`-H`، `--uncovered`، `--lcov`) |
| `v missdoc` | کدام توابع عمومی کامنت مستندات ندارند؟ (`-p`، `--verify`) |
| `v check-md` | آیا بلوک‌های V در این Markdown کامپایل می‌شوند؟ |
| `v bump` | نسخه در `v.mod` را جلو ببر (`--patch`، `--minor`، `--major`) |
| `v bin2v` | این فایل‌ها را به عنوان ثابت‌های V تعبیه کن |
| `v time`، `v repeat`، `v retry` | چقدر طول می‌کشد و آیا ناپایدار است؟ |
| `v mcp` | یک عامل کدنویسی چگونه با این کامپایلر صحبت می‌کند؟ (`serve`، `tools`، `install`) |
| `v skills` | این کامپایلر کدام مهارت‌های عامل را همراه دارد؟ (`list`، `add`، `update`) |
| `v -check` | آیا کد V هنوز کامپایل می‌شود؟ |
| `v -profile` | برنامه وقتش را کجا می‌گذراند؟ |
| `v doctor`، `v env` | این نصب چه کار می‌کند؟ |
| `v up`، `v clean` | به‌روزرسانی کامپایلر، حذف باقی‌مانده‌های ساخت |
| `v install`، `v list`، `v outdated`، `v update`، `v upgrade`، `v remove` | مدیریت بسته |
| `v link`، `v unlink` | استفاده از یک checkout محلی به عنوان ماژول نصب‌شده |
| `v tool` | اجرای یک ماژول ابزار با نام |

## تمرین‌ها

1. `v fmt -l .` را در یک پروژه اجرا کنید، یک فایل فهرست‌شده را با `-w` قالب‌بندی کنید و تأیید کنید از فهرست ناپدید می‌شود.
2. دو تابع `test_` اضافه کنید، یکی را شکست دهید و با `-run-only` فقط دیگری را اجرا کنید.
3. یک برنامه کوچک را با `-profile profile.txt` کامپایل کنید، سپس گزارش را بر اساس زمان انحصاری مرتب و کندترین تابع را نام ببرید.

## بعدی

[فصل ۲۰: پروژه پایانی: برنامه وب](ch20-final-project.md)
