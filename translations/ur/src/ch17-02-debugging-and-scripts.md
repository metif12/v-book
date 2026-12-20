# ڈیبگنگ اور اسکرپٹس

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

#### تشخیص: v doctor اور v env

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

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## کوریج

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

## کمپائلر کی خرابی چھوٹی کرنا

`v reduce` ناکام پروگرام کو سب سے چھوٹے سورس تک محدود کر دیتا ہے جو خرابی دوبارہ پیدا کرے:

```bash
v reduce -m 'unknown function' bad.v
```

`-m` کے بغیر یہ صرف C کمپائلیشن کی خرابی ڈھونڈتا ہے، اس لیے چیکر کی خرابی کے لیے اس کا متن دینا پڑتا ہے۔ نتیجہ موجودہ فولڈر میں `rpdc_<file>.v` میں آتا ہے۔
اسے `v bug` کے ساتھ ملائیں، جو GitHub پر پہلے سے بھرا ہوا ایشو کھولتا ہے، تاکہ رپورٹ کم سے کم ریپروڈیوسر لے کر جائے، اس فائل کے بجائے جسے آپ اتفاقاً ایڈٹ کر رہے تھے۔

## وقت ناپنا اور دہرانا

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

جب آپ سوچیں کہ دو کمانڈز میں سے کون واقعی سستی ہے، `v time` جواب ہے۔ `v repeat` کمانڈ کئی بار چلا کر اوسط اور پھیلاؤ بتاتا ہے،
`-w` وارم اپ رنز، `-s` سیریز اور CI کے لیے `-m`/`-f` ریگریشن حدود کے ساتھ۔
`v retry` ناقابلِ بھروسہ نیٹ ورک کالز یا مصروف پورٹ کے لیے ہے؛ `-r` اور `-t` اس کی
حدود بدلتے ہیں، اور کمانڈ سے پہلے `--` اس کے اپنے فلیگز V کے پارسر سے دور رکھتا ہے۔

## پروفائلنگ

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
[کارکردگی اور بینچ مارکنگ](ch19-performance-and-benchmarking.md) میں یہ پیٹرن ہے۔

