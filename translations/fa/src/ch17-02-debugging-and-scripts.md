# دیباگ و اسکریپت‌ها

V ships a small debugger. Put `$dbg` where you want to stop, run the program, and a REPL opens with the scope ready:

```v no_run
fn main() {
	for i in 0 .. 3 {
		$dbg
		println(i)
	}
}
```

Commands include `scope`, `p <var>`, `w`/`u` to watch and unwatch, `l` to list source, `bt` for a backtrace, `c` to continue and `q` to quit. For C-level debugging, build with `-g` (V source locations) or `-cg` (C locations) and open the binary in `gdb` or `lldb`.

## Vsh scripts

A `.vsh` file is a V script: it runs without a separate compile step, and `os` is imported for you, so `mkdir()` works unqualified:

```bash
#!/usr/bin/env -S v
mkdir('build')!
execute('ls')
```

`v script.vsh` runs it, and on Unix-like systems `chmod +x` plus the shebang makes it directly executable. The book's own `tools/*.vsh` gates are written this way.

#### تشخیص: v doctor و v env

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

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## پوشش

پوشش فرایندی دو مرحله‌ای است: با `-coverage` کامپایل کنید، اجرا کنید، سپس شمارنده‌ها را بخوانید.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

پوشه پوشش را بین اجراها حذف کنید: شمارنده‌ها ضمیمه می‌شوند، پس پوشه‌ای کهنه پوششی را گزارش می‌کند که دیگر وجود ندارد. `-no-skip-unused` گاهی لازم است تا توابعی که فقط از طریق بازتاب قابل دسترسی‌اند کامپایل و شمرده شوند.

## کوچک کردن خطای کامپایلر

`v reduce` برنامه شکست‌خورده را به کوچک‌ترین سورسی که هنوز خطا را بازتولید می‌کند کاهش می‌دهد:

```bash
v reduce -m 'unknown function' bad.v
```

بدون `-m` فقط دنبال خطای کامپایل C می‌گردد، پس خطای یک بررسی‌کننده متنش را لازم دارد. نتیجه در `rpdc_<file>.v` در پوشه جاری می‌نشیند. با `v bug` جفتش کنید، که یک issue پیش‌پرشده در GitHub باز می‌کند، تا گزارش به جای فایلی که تصادفاً در حال ویرایشش بودید یک بازتولیدکننده کمینه داشته باشد.

## زمان‌گیری و تکرار

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` پاسخ است وقتی می‌پرسید کدام‌یک از دو دستور واقعاً ارزان‌تر است. `v repeat` یک دستور را چند بار اجرا می‌کند و میانگین و پراکندگی گزارش می‌دهد، با اجراهای گرم‌کردن `-w`، سری‌های `-s` و حدهای رگرسیون `-m`/`-f` برای CI. `v retry` برای فراخوانی‌های شبکه ناپایدار یا پورت شلوغ است؛ `-r` و `-t` حدهایش را تغییر می‌دهند، و `--` پیش از دستور فلگ‌های خودش را از تجزیه‌کننده V بیرون نگه می‌دارد.

## پروفایلینگ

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

برای اندازه‌گیری سریع، یک کرنومتر داخل برنامه اغلب کافی است - [کارایی و بنچمارک](ch19-performance-and-benchmarking.md) الگو را دارد.

