# الفصل 19: الأدوات

الأمر `v` سلسلة أدوات، لا مجرد مصرِّف. يغطي هذا الفصل
الأوامر التي ستمتد إليها فعلاً، وما يفعله كل واحد، وما يطبعه.

## الأساسيات

### v fmt

ينسّق مصدر V. `v fmt` يكتب المصدر المنسّق إلى المخرجات القياسية،
فـ `-w` هو ما يغيّر الملف:

```bash
v fmt -w .                  # every V file here and below
v fmt -w main.v             # one file
cat main.v | v fmt          # from stdin, to stdout
v fmt -diff main.v          # show what would change
v fmt -l .                  # list the files that need formatting
v fmt -verify .             # check without writing: the CI form
```

`-verify` و `-c` يفحصان كليهما، و`-c` أسرعهما و`-verify`
الأدق. `-w` هو ما تريده عند الحفظ. لإبقاء كتلة كود كما كُتبت
بالضبط، غلّفها بـ `// vfmt off` و `// vfmt on`.

افتراضياً يهاجر `v fmt` أيضاً وحدة `json` المحذوفة إلى `json2`؛ مرّر
`-no-migrate-json2` لترك الاستيرادات كما هي.

### v vet

يبلّغ عن تراكيب كود مشبوهة. إنه معنيّ بالصحة والشكل، لا
بالتصريف، لذا شغّله قبل `v test`:

```bash
v vet .                     # report on the whole project
v vet -W .                  # exit 1 even for warnings: use it in CI
v vet -F .                  # also flag empty and very long functions
v vet -I .                  # suggest functions that could be inlined
v vet -r .                  # find repeated pieces of code
```

يعلّم أيضاً زلات الأسلوب مثل المسافات البادئة بمسافات، مما يجعله
زوج عيون رخيصاً على ملف لم يمر بـ `v fmt` بعد.

### v test

يشغّل ملفات `_test.v` في مجلد أو ملف:

```bash
v test .
v test mymodule/mymodule_test.v
```

دوال `test_` تُستدعى تلقائياً، و`assert` داخلها يسجّل
الفشل مع موقعه.

#### تشغيل اختبار محدد

`-run-only` يأخذ نمط glob، ولا تعمل إلا دوال `test_` المطابقة.
والملف بلا دالة مطابقة يُتخطى:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

أنماط glob تدعم `*` و `?` - وليست تعبيرات نمطية. خطأ مطبعي في النمط
لا يطابق شيئاً، ومع ذلك تبلّغ V بالنجاح، لذا افحص الإجمالي.

#### خيارات اختبار أخرى

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

### v doc

يولّد توثيق وحدة من تعليقات توثيقها. الوحدة تُسمّى
ولا يُشار إليها بمسار:

```bash
v doc strings
v doc os File
v doc -o docs/ strings
v doc -f markdown -o stdout strings
```

`v vlib-docs` يعرض توثيق كل وحدات المكتبة القياسية
دفعة واحدة. `-all` يشمل التعريفات الخاصة، و`-os cross` يوثّق رموز كل
المنصات، و`-check-examples` يصرّف الأمثلة في تعليقات
التوثيق دون تشغيلها.

## التعمق أكثر

### قراءة الكود عبر المصرِّف

ثلاثة أوامر تجيب عن أسئلة حول قاعدة كود دون قراءة كل ملف:

```bash
v ast -p site/main.v        # the AST of one file as JSON
v where fn main -mod main   # where a symbol is declared
v mod why veb               # which import chain pulls in a module
```

`v ast` بدون `-p` يكتب `site/main.json` بدلاً من الطباعة. `v where`
يأخذ نوعاً (`fn`، `struct`، `method`، `enum`، `const`، ...) واسماً، ويبحث
في vlib أيضاً ما لم يحصره `-mod main` بالمشروع. `v mod why`
يطبع وحدة لكل سطر، من المشروع نزولاً إلى الوحدة التي سألت عنها؛
ولوحدة لا يستوردها شيء يقول ذلك، وهذه الحالة التي تستحق التصرف.

### التغطية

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

### تصغير خطأ المصرِّف

`v reduce` يقلّص برنامجاً فاشلاً إلى أصغر مصدر ما زال
يعيد إنتاج الخطأ:

```bash
v reduce -m 'unknown function' bad.v
```

بدون `-m`، لا يبحث إلا عن خطأ تصريف C، فخطأ مدقق يحتاج
تمرير نصه. النتيجة تذهب إلى `rpdc_<file>.v` في المجلد الحالي.
اقرنه بـ `v bug`، الذي يفتح مشكلة معبأة مسبقاً على GitHub، فيحمل التقرير
مُعيد إنتاج أصغر بدلاً من الملف الذي كنت تعدّله صدفةً.

### نظافة المشروع

```bash
v missdoc src/             # public functions with no documentation comment
v missdoc -p src/          # include private functions
v check-md README.md       # are the ```v blocks in this markdown correct?
v bump --patch             # bump the version in v.mod (--minor, --major)
v git-fmt-hook status      # is the pre-commit format hook installed?
v git-fmt-hook install     # install it
```

`v missdoc --verify` يخرج برمز غير صفري عند غياب التوثيق، وهو الشكل المناسب
لـ CI. `v check-md` يصرّف أمثلة V في ملف markdown - الفكرة نفسها
كأداة هذا الكتاب `tools/code_check.vsh` - ويبلّغ عن الكتل المعطوبة
أو غير المنسّقة. `v bump` يجد أول سطر يشبه إصداراً في `v.mod` (أو في
الملفات التي تسميها) ويزيده.

### تضمين الملفات

`v bin2v` يحوّل ملفات عشوائية إلى ثوابت V، فيستطيع برنامج حمل
صوره وخطوطه بدلاً من قراءتها من القرص:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

الملف المولَّد يحمل `logo_png` و `logo_png_len` (ثوابت خاصة، فولّده
في الوحدة التي تستخدمه). بدون `-w` يذهب المصدر إلى
المخرجات القياسية. لملف واحد، `$embed_file('logo.png')` يفعل الشيء نفسه وقت التصريف.

### التوقيت والتكرار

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

### التحدث إلى وكلاء البرمجة: v mcp

تشحن V خادم Model Context Protocol يعرّض المصرِّف نفسه
كأدوات:

```bash
v mcp tools                     # what it offers, and exit
v mcp serve                     # serve over stdio
v mcp install opencode          # write the client configuration
```

الأدوات تجيب عن أسئلة يعرفها المصرِّف فقط: ما يعلنه ملف
(`v_symbols`)، أين يُستخدم رمز (`v_references`)، هل الكود يتحقق نوعياً
(`v_check`)، ما توقيع دالة من المكتبة القياسية (`v_stdlib_doc`)، إضافةً إلى
أدوات التنسيق وإعادة التسمية والتحرير المحروس. `v mcp serve --read-only` لا يسجّل
أي أداة كتابة، و`v mcp install --print` يعرض المدخل دون
كتابته. العملاء الذين يعرفهم: opencode وclaude-code وcursor وvscode وzed و
gemini.

### مهارات مرفقة بالمصرِّف

يحمل المصرِّف أيضاً مهارات للوكلاء - مجموعات تعليمات قصيرة للمهام
الشائعة:

```bash
v skills list              # what is bundled and what is installed
v skills add v-tools       # install one for this project
v skills update            # refresh installed skills
v skills remove v-tools    # uninstall one
```

### فحص بناء

`-check` علم بناء: يمسح ويحلل ويفحص كل دالة دون
إنتاج ملف تنفيذي.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

إنه الإجابة السريعة عن "هل ما زال هذا يُصرَّف"، وهو ما يشغّله المحرر
عند الحفظ. لا يلتقط الأخطاء التي تظهر فقط أثناء تصريف C أو
الربط - لذلك تحتاج بناءً حقيقياً.

### التصريف المتقاطع

تستطيع V تصريف الكود لأنظمة تشغيل ومعماريات أخرى من جهاز
واحد:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[التصريف المتقاطع والنشر](ch21-cross-compilation-and-deployment.md)
يغطي بناءات الإنتاج وخط الإصدار.

### قياس الأداء (Profiling)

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
[الأداء والقياس المرجعي](ch22-performance-and-benchmarking.md) فيه
النمط.

### التشخيص: v doctor و v env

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

### المواكبة: v up و v clean

`v up` يحدّث مصرِّف V من GitHub، ثم يفحص TinyCC المرفق
للتحديثات ويحذف الذاكرات المؤقتة القديمة عندما يتغير شيء:

```bash
v up
v up -prod      # build the updated compiler with optimizations
```

البناء يترك ملفه التنفيذي بجانب المصادر، مسمّى على اسمها. `v clean`
يزيل ذلك الاسم بالضبط، ولا شيء غير:

```bash
v clean .                # remove the binary a `v .` build would write
v clean -n .             # show what it would do
```

## الحزم والأدوات

تُثبَّت الوحدات من [VPM](https://vpm.url4e.com) في `~/.vmodules`:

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

الاعتماديات المحلولة لمشروع تُسجَّل في `v.mod.lock`، و
`v install --locked` يرفض حلها بشكل مختلف.

`v link` ينشئ رابطاً رمزياً للمشروع الحالي في `~/.vmodules`، وهكذا
تطوّر وحدة وتستخدمها في الوقت نفسه. `v unlink` يتراجع عن ذلك.

`v tool NAME` يبني ويشغّل وحدة أداة بالاسم، كما يحلها الاستيراد -
دون مسار تتذكره:

```bash
v tool greet        # run ~/.vmodules/greet, or a checkout beside the project
v tool              # list the tool modules V can see
```

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| تشغيل `v fmt` وتوقع تغير الملف | المصدر المنسّق يُطبع فقط | استخدم `v fmt -w` |
| استخدام `v fmt -c` كبوابة CI الوحيدة | أسرع لكن أقل دقة من `-verify` | استخدم `-verify` في CI |
| خطأ مطبعي في `-run-only` | لا شيء يطابق، وتبلّغ V بالنجاح مع 0 اختبار | افحص النمط والإجمالي |
| توقع أن `v -check` يلتقط أخطاء C | يُحلَّل ويُفحص كود V فقط | نفّذ بناءً حقيقياً أيضاً |
| `v up` داخل خط أنابيب CI | يغيّر المصرِّف تحت البناء | ثبّت إصداراً |
| اعتبار `v doctor` اختيارياً في تقرير خطأ | يحمل تحذيرات تعارض vlib/المصرِّف | الصقه كاملاً |
| تشغيل `v watch` في سكربت | يظل يعمل ويعيد التشغيل عند كل تغيير | شغّله في طرفية |
| إعادة استخدام مجلد تغطية | العدادات تُضاف، فالتقرير قديم | احذفه بين التشغيلات |

## مرجع

| الأمر | عمّن يجيب |
|---|---|
| `v fmt` | هل المصدر منسّق؟ (`-w`، `-diff`، `-l`، `-verify`، `-c`) |
| `v vet` | هل يبدو شيء مشبوهاً؟ (`-W`، `-F`، `-I`، `-r`، `-p`) |
| `v test` | هل تنجح الاختبارات؟ (`-run-only`، `-stats`، `VTEST_ONLY`) |
| `v doc` | ماذا توثّق هذه الوحدة؟ (`-all`، `-f`، `-o`، `-os cross`) |
| `v ast` | ما شكل هذا الملف؟ (`-p` لـ JSON على المخرجات القياسية) |
| `v where` | أين يُعرَّف هذا الرمز؟ (`-mod`، `-dir`، `-vis`) |
| `v mod why` | ما الذي يستورد هذه الوحدة؟ |
| `v reduce` | ما أصغر مصدر ما زال يفشل؟ |
| `v cover` | ماذا نفّذ تشغيل الاختبارات؟ (`-H`، `--uncovered`، `--lcov`) |
| `v missdoc` | أي الدوال العامة تفتقد تعليق توثيق؟ (`-p`، `--verify`) |
| `v check-md` | هل كتل V في هذا Markdown تُصرَّف؟ |
| `v bump` | قدّم الإصدار في `v.mod` (`--patch`، `--minor`، `--major`) |
| `v bin2v` | ضمّن هذه الملفات كثوابت V |
| `v time`، `v repeat`، `v retry` | كم يستغرق، وهل هو متقلب؟ |
| `v mcp` | كيف يتحدث وكيل برمجة إلى هذا المصرِّف؟ (`serve`، `tools`، `install`) |
| `v skills` | أي مهارات وكلاء يشحنها هذا المصرِّف؟ (`list`، `add`، `update`) |
| `v -check` | هل كود V ما زال يُصرَّف؟ |
| `v -profile` | أين يقضي البرنامج وقته؟ |
| `v doctor`، `v env` | ماذا يفعل هذا التثبيت؟ |
| `v up`، `v clean` | حدّث المصرِّف، أزل بقايا البناء |
| `v install`، `v list`، `v outdated`، `v update`، `v upgrade`، `v remove` | إدارة الحزم |
| `v link`، `v unlink` | استخدم نسخة محلية كوحدة مثبّتة |
| `v tool` | شغّل وحدة أداة بالاسم |

## تمارين

1. شغّل `v fmt -l .` في مشروع، نسّق ملفاً واحداً مسروداً بـ `-w`، وتأكد أنه اختفى من القائمة.
2. أضف دالتي `test_`، اجعل واحدة تفشل، وشغّل الأخرى فقط بـ `-run-only`.
3. صرّف برنامجاً صغيراً بـ `-profile profile.txt`، ثم رتّب التقرير بالوقت الحصري وسمِّ أبطأ دالة.

## التالي

[الفصل 20: المشروع النهائي: تطبيق ويب](ch20-final-project.md)
