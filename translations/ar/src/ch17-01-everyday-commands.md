# الأوامر اليومية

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

## v vet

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

## v test

يشغّل ملفات `_test.v` في مجلد أو ملف:

```bash
v test .
v test mymodule/mymodule_test.v
```

دوال `test_` تُستدعى تلقائياً، و`assert` داخلها يسجّل
الفشل مع موقعه.

### تشغيل اختبار محدد

`-run-only` يأخذ نمط glob، ولا تعمل إلا دوال `test_` المطابقة.
والملف بلا دالة مطابقة يُتخطى:

```bash
v test . -run-only test_parse*
v test . -run-only test_foo,test_bar
```

أنماط glob تدعم `*` و `?` - وليست تعبيرات نمطية. خطأ مطبعي في النمط
لا يطابق شيئاً، ومع ذلك تبلّغ V بالنجاح، لذا افحص الإجمالي.

### خيارات اختبار أخرى

```bash
v -stats test .             # per-test timing and assertion counts
VTEST_ONLY=strings v test . # only test files whose path contains "strings"
```

#### المواكبة: v up و v clean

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

البناءات تُخزَّن مؤقتاً لكل وحدة افتراضياً: الوحدات غير المتغيرة تعيد استخدام تعريفاتها المحللة وكائناتها الأصلية، ولهذا يكون البناء الثاني للمشروع أسرع بكثير. و`-nocache` يعطّل ذلك لبناء واحد، و`v wipe-cache` يزيل الذاكرة المؤقتة عندما تشك في أنها قديمة. (علم `-usecache` القديم اختفى: التخزين المؤقت مفعّل ببساطة.)

## v doc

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
## قراءة الكود عبر المصرِّف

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

## نظافة المشروع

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

## تضمين الملفات

`v bin2v` يحوّل ملفات عشوائية إلى ثوابت V، فيستطيع برنامج حمل
صوره وخطوطه بدلاً من قراءتها من القرص:

```bash
v bin2v -m main -w assets.v logo.png font.ttf
```

الملف المولَّد يحمل `logo_png` و `logo_png_len` (ثوابت خاصة، فولّده
في الوحدة التي تستخدمه). بدون `-w` يذهب المصدر إلى
المخرجات القياسية. لملف واحد، `$embed_file('logo.png')` يفعل الشيء نفسه وقت التصريف.

## فحص بناء

`-check` علم بناء: يمسح ويحلل ويفحص كل دالة دون
إنتاج ملف تنفيذي.

```bash
v -check .          # the whole project
v -check main.v     # one file
```

إنه الإجابة السريعة عن "هل ما زال هذا يُصرَّف"، وهو ما يشغّله المحرر
عند الحفظ. لا يلتقط الأخطاء التي تظهر فقط أثناء تصريف C أو
الربط - لذلك تحتاج بناءً حقيقياً.

## التصريف المتقاطع

تستطيع V تصريف الكود لأنظمة تشغيل ومعماريات أخرى من جهاز
واحد:

```bash
v -os windows main.v
v -os linux main.v
v -os macos main.v
v -os linux -arch amd64 main.v
v -os linux -arch arm64 main.v
```

[التصريف المتقاطع والنشر](ch18-cross-compilation-and-deployment.md)
يغطي بناءات الإنتاج وخط الإصدار.

