# التصحيح والاسكربتات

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

#### التشخيص: v doctor و v env

`v doctor` يطبع التفاصيل التي يحتاجها تقرير خطأ: إصدار المصرِّف، وحالة
git، والبيئة، وسلسلة أدوات C التي وجدها. ويعلّم أيضاً `vlib`
لا ينتمي إلى الملف التنفيذي `v`، أو نسخة ليست عند
الالتزام الذي بُنيت منه V.

```bash
v doctor
```

`v env` يطبع الإعدادات التي يستخدمها المصرِّف، واحدة لكل سطر، مع القيمة التي
تعود إليها V عندما لا يُضبط متغير - `VEXE`، و`VROOT`، و`VOS`،
و`VARCH`، و`VMODULES`، و`VTMP`. اسم واحد يعطي قيمته فقط، وهو ما تريده
استبدالة صدفة، و`-json` يعطيها كلها ككائن واحد:

```bash
v env
v env VMODULES
v env -json
```

## Watching a program

`v watch run main.v` rebuilds and restarts the program whenever a `.v` file changes. With veb, `v watch -d veb_livereload run .` also refreshes the browser: stylesheet changes apply in place, and page edits keep scroll position, focus and typed form values.
## التغطية

التغطية عملية بخطوتين: صرّف بـ `-coverage`، شغّل، ثم اقرأ
العدادات.

```bash
v -coverage vcov/ test .    # record what the run entered
v cover vcov/               # a report per file
v cover vcov/ -H            # the hottest lines
v cover vcov/ --uncovered   # functions no run entered
v cover vcov/ --lcov out.info   # the format CI tools read
```

احذف مجلد التغطية بين التشغيلات: العدادات تُضاف إليه، فمجلد قديم
يبلّغ عن تغطية لم تعد موجودة. و`-no-skip-unused` مطلوب أحياناً حتى تُصرَّف
الدوال التي لا يمكن الوصول إليها إلا عبر الانعكاس وتُعدّ.

## تصغير خطأ المصرِّف

`v reduce` يقلّص برنامجاً فاشلاً إلى أصغر مصدر ما زال
يعيد إنتاج الخطأ:

```bash
v reduce -m 'unknown function' bad.v
```

بدون `-m`، لا يبحث إلا عن خطأ تصريف C، فخطأ مدقق يحتاج
تمرير نصه. النتيجة تذهب إلى `rpdc_<file>.v` في المجلد الحالي.
اقرنه بـ `v bug`، الذي يفتح مشكلة معبأة مسبقاً على GitHub، فيحمل التقرير
مُعيد إنتاج أصغر بدلاً من الملف الذي كنت تعدّله صدفةً.

## التوقيت والتكرار

```bash
v time CMD              # how long CMD took, and its exit code
v repeat -r 5 "v version"   # repeat and collect statistics
v retry CMD             # rerun until it succeeds (10 retries, 15 minutes)
```

`v time` هي الإجابة عندما تتساءل أي الأمرين فعلاً أرخص. `v repeat`
يشغّل أمراً عدة مرات ويبلّغ عن متوسط وتشتت، مع `-w` لتشغيلات
إحماء، و`-s` للسلاسل، و`-m`/`-f` لحدود الانحدار في CI.
`v retry` للاستدعاءات الشبكية المتقلبة أو منفذ مشغول؛ و`-r` و `-t` تغيّران
حدوده، و`--` قبل الأمر يبقي أعلامه خارج محلل V.

## قياس الأداء (Profiling)

قياس الأداء علم بناء لا أمر. `-profile` يجهّز البرنامج، ويكتب ملف أداء عند خروجه، و`-prof` الكتابة الأقصر:

```bash
v -profile profile.txt run main.v   # write the report to profile.txt
v -prof run main.v                  # print the report to standard output
```

التقرير خمسة أعمدة: عدد الاستدعاءات، والوقت الكلي، والوقت الحصري، ومتوسط
الوقت، واسم الدالة. عمود الوقت الحصري هو ما يُظهر أين يقضي
البرنامج وقته فعلاً، وهو الذي تُرتّب عليه:

```bash
sort -n -k3 profile.txt | tail
```

رفقاء مفيدون:

```bash
v -profile-fns println,main -profile run main.v   # only these functions and what they call
v -profile-no-inline -profile profile.txt run main.v   # leave @[inline] out of the report
v -d no_profile_startup -profile - run main.v     # leave module init out of the report
```

لقياس سريع، ساعة إيقاف داخل البرنامج تكفي غالباً -
[الأداء والقياس المرجعي](ch19-performance-and-benchmarking.md) فيه
النمط.

