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

تشحن V خادم Model Context Protocol (MCP) يعرّض المصرِّف نفسه
كأدوات. MCP هو البروتوكول الذي تتحدثه وكلاء البرمجة والمحررات؛ والخادم
هو كيف يسأل الوكيل V بدلاً من التخمين.

```bash
v mcp tools                     # list the tools, and exit
v mcp serve                     # serve over stdio: what editors launch
v mcp serve --http 127.0.0.1:8080  # serve over Streamable HTTP instead
v mcp serve --read-only         # register no tool that writes a file
v mcp serve --root src          # resolve relative paths against src
```

الأدوات تجيب عن أسئلة يعرفها المصرِّف فقط: ما هذا المشروع
(`v_project_info`)، وما يعلنه ملف (`v_symbols`)، وما يوجد عند موضع
(`v_symbol_at`)، وأين يُستخدم رمز (`v_references`)، وتوقيع دالة
من المكتبة القياسية (`v_stdlib_doc`)، وهل الكود يتحقق نوعياً (`v_check`)،
وهل تنجح الاختبارات (`v_test_run`)، ومسارات تطبيق veb (`v_veb_routes`)،
إضافةً إلى أدوات التنسيق وإعادة التسمية والتحرير المحروس (`v_format`،
`v_rename_symbol`، `v_edit_replace`).
المحلل والمنسق يعملان داخل العملية، فيجيبان بدقة عن كود
لا يُصرَّف بعد؛ و`v_check` يشغّل المصرِّف، فإجابته هي ما سيعطيه
البناء.

سجّل الخادم مع عميل بدلاً من تحرير JSON الخاص به يدوياً:

```bash
v mcp install                   # show the entry for every client it finds
v mcp install opencode          # write it into opencode's configuration
v mcp install --project         # the project file instead of the user one
v mcp install claude-code --print  # print it, write nothing
v mcp uninstall opencode        # remove it again
v mcp uninstall --all           # remove it from every client that has it
```

العملاء الذين يعرفهم:

| العميل | ملف المستخدم | ملف المشروع | المفتاح |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/opencode.json` | `opencode.json` | `mcp` |
| Claude Code | `~/.claude.json` | `.mcp.json` | `mcpServers` |
| Cursor | `~/.cursor/mcp.json` | `.cursor/mcp.json` | `mcpServers` |
| VS Code | `<config>/Code/User/mcp.json` | `.vscode/mcp.json` | `servers` |
| Zed | `settings.json` الخاص بـ Zed | - | `context_servers` |
| Gemini CLI | `~/.gemini/settings.json` | `.gemini/settings.json` | `mcpServers` |

مدخل opencode، كما يكتبه `v mcp install`، يبدو هكذا:

```json
{
  "mcp": {
    "v": {
      "command": ["C:\\Users\\you\\v\\v.exe", "mcp", "serve"],
      "type": "local",
      "enabled": true
    }
  }
}
```

العملاء الآخرون يأخذون نص `command` مع مصفوفة `args` بدلاً من مصفوفة
`command` واحدة. المدخل يسمّي المصرِّف الذي شغّل المثبّت، بمساره
الكامل، فيظل يعمل عندما يتغير `PATH`. والمثبّت يحرّر الملف
نصياً: التعليقات حول المدخل تبقى، والإعدادات الأخرى لا تُمس،
وJSON غير الصالح يُبلَّغ عنه بدلاً من إعادة كتابته. ولا يكتب أي رمز أو
بيانات اعتماد - لا شيء للمصادقة.

حلقة مفيدة بعد اتصال الخادم:

1. `v_project_info` مرة واحدة، لمعرفة الوحدة والمصرِّف والجذر.
2. `v_symbols` قبل قراءة ملف؛ يحمل تعليقات التوثيق.
3. `v_check` بعد كل تغيير؛ يعيد الملف والسطر والعمود.
4. `v_test_run` للسلوك - لا يستطيع `v_check` التقاط نتيجة خاطئة.

ينشر الخادم أيضاً موارد: كل نص مساعدة مثبّت قابل للقراءة
كـ `v://help/<topic>`، والمهارات المرفقة قابلة للقراءة كـ
`skill://<name>/<path>`.

### مهارات الوكلاء: v skills

يحمل المصرِّف أيضاً مهارات للوكلاء - مجموعات تعليمات قصيرة
يحمّلها الوكيل عندما تطابقها مهمة. المهارة مجلد بنقطة دخول
`SKILL.md`، وهو التخطيط الذي تقرأه وكلاء البرمجة بالفعل.

```bash
v skills list                 # the bundled catalogue and what is installed
v skills add v-lang           # install one into this project
v skills add v-tools --global # install one for the current user
v skills update               # refresh stale project skills
v skills update --global      # refresh stale global skills
v skills path v-lang          # where is it installed?
v skills remove v-lang        # uninstall one
```

مهارات المشروع تعيش في `.agents/skills/<name>/` والمهارات العامة في
`~/.agents/skills/<name>/`. ثبّت فقط ما يحتاجه العمل: يستطيع الوكيل حمل
الأسماء والأوصاف في سياقه وتحميل المهارة الكاملة عند الطلب.
ويسجّل المثبّت ما كتبه في `origin.json` بجانب مجلدات
المهارات، وهكذا يميّز `update` النسخة القديمة غير المتغيرة (`stale`) عن
نسخة معدّلة محلياً (`edited or unrecorded`). و`--force` يستبدل التعديلات المحلية،
و`--dry-run` يعاين، و`v up -skills` يحدّث المهارات العامة أثناء
تحديث V.

### مخرجات المصرِّف الصديقة للوكلاء

الوكيل الذي يقرأ مخرجات المصرِّف يريد بنية، لا مقتطف مصدر. ثلاثة
أعلام تتحكم بذلك:

```bash
v -check -json-errors main.v    # one JSON object per diagnostic
v -check -agent-errors main.v   # the same, plus an agent envelope
v -nocolor -check main.v        # no ANSI escapes
```

`-json-errors` يطبع كل خطأ وتحذير وملاحظة ككائن JSON واحد لكل سطر
على stderr، مع `file` و`line` و`col` و`end_line` و`end_col` و`severity` و
`message`. الأسطر والأعمدة تبدأ من 1 والأعمدة تُعدّ بالبايتات.

`-agent-errors` يستلزم `-json-errors` ويضيف `error_code` (رمز ثابت مثل
`E_CHECK_UNDEFINED_VAR`)، و`context_snippet` (سطر المصدر المخالف)،
و`explanation`، و`suggested_fix`، و`doc_url`، و`location`. الرموز
موثقة في `SKILL.md` في جذر مستودع V. و`-ai-diagnostics` و
`-agent-diagnostics` مقبولان كأسماء بديلة. و`v mcp` يطلب هذا الشكل
لـ `v_check` و`v_test_run` تلقائياً، فيحصل عليه الوكيل الذي يستخدم خادم
MCP دون تمرير العلم.

لملف يحتوي `x := y + 1` حيث `y` غير معرّف، يطبع `-agent-errors`
هذا (منسّق هنا للقراءة؛ المصرِّف يطبعه على سطر واحد):

```json
{
  "file": "main.v",
  "line": 2,
  "col": 7,
  "end_line": 2,
  "end_col": 8,
  "severity": "error",
  "message": "undefined variable: `y`",
  "error_code": "E_CHECK_UNDEFINED_VAR",
  "context_snippet": "\tx := y + 1",
  "explanation": "V requires every variable to be declared before it is used. An identifier that resolves to no declaration in scope is an error.",
  "suggested_fix": "Declare the variable before use, for example `name := value`, or fix the typo in its name.",
  "doc_url": "https://github.com/vlang/v/blob/master/SKILL.md#E_CHECK_UNDEFINED_VAR",
  "location": { "file": "main.v", "line": 2, "column": 7 }
}
```

`-color` و`-nocolor` يفرضان تلوين ANSI أو يلغياه؛ ملف سجل أو أنبوب
يريد `-nocolor`. و`-W` يحوّل التحذيرات إلى أخطاء، وهو ما تريده مهمة CI.
التشخيصات تذهب إلى stderr، فيبقى stdout نظيفاً لمخرجات البرنامج نفسه.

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

البناءات تُخزَّن مؤقتاً لكل وحدة افتراضياً: الوحدات غير المتغيرة تعيد استخدام تعريفاتها المحللة وكائناتها الأصلية، ولهذا يكون البناء الثاني للمشروع أسرع بكثير. و`-nocache` يعطّل ذلك لبناء واحد، و`v wipe-cache` يزيل الذاكرة المؤقتة عندما تشك في أنها قديمة. (علم `-usecache` القديم اختفى: التخزين المؤقت مفعّل ببساطة.)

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
| تحليل تشخيصات ملوّنة في سكربت | تهربات ANSI تلوّث النص | `-nocolor`، أو `-json-errors` للبنية |
| توقع أن `v mcp install` يحتاج رمزاً | المدخل يسمّي المصرِّف، لا شيء غيره | لا شيء لإعداده |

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
| `v skills` | أي مهارات وكلاء يشحنها هذا المصرِّف؟ (`list`، `add`، `update`، `remove`، `path`) |
| `v -check` | هل كود V ما زال يُصرَّف؟ |
| `v -json-errors`، `v -agent-errors` | هل يستطيع أداة قراءة التشخيصات كـ JSON؟ (صيغة الوكيل تستلزم صيغة JSON) |
| `v -color`، `v -nocolor` | هل يجب أن تحتفظ التشخيصات بألوان ANSI؟ |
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
