# التصريف المتقاطع والنشر

اللغة المصرَّفة تستحق قيمتها في نهاية الخط: أمر واحد
ينتج ملفاً تنفيذياً بلا بيئة تشغيل تُثبَّت. يغطي هذا الفصل الاستهداف
لأنظمة تشغيل أخرى، وبناء ملف تنفيذي للإصدار، وتغليف ما يخرج.

الفكرة الوحيدة وراء كل هذا: V تولّد C لـ *الهدف*، وسلسلة أدوات C تربطه. `-os` و `-arch` يختاران الهدف؛ ونجاحك في الحصول على
ملف تنفيذي يعتمد على وجود رابط مطابق.

## الأساسيات

### البناء للمضيف

بلا أعلام، `v file.v` يكتب ملفاً تنفيذياً بجانب المصدر، و`-o`
يقول أين:

```bash
v main.v               # ./main next to main.v
v -o build/app main.v  # the parent directory is created if needed
v run main.v           # build, run, and delete the binary afterwards
```

`-o build/app` الذي ينشئ `build/` ليس تخميناً: V تنشئ مسار المخرجات.

### اختيار هدف

`-os` يختار نظام التشغيل و`-arch` معمارية المعالج:

```bash
v -os windows -arch amd64 -o app.exe main.v
v -os linux   -arch amd64 -o app-linux main.v
v -os macos   -arch arm64 -o app-macos main.v
```

الأهداف المختبرة باستمرار هي `windows` و `linux` و `macos`. `v help
build-c` يسرد الباقي - `freebsd`، `openbsd`، `android`، `ios`، `haiku`،
`wasm32` وأكثر - لكن دعمها يتغير بمرور الوقت، فمخرجات المساعدة
لـ `v` لديك هي المرجع.

ما يحدث فعلاً يعتمد على المضيف. البرنامج الذي يستخدم V البحتة فقط
لا يحتاج مكتبات هدف *لتوليد* الكود، لكن الربط النهائي ما زال يشغّل
مصرِّف C للهدف. على مضيف Windows بالمصرِّف الافتراضي، هدف Linux
يتوقف عند الربط:

```text
linking target linux/amd64 from host windows/amd64 is not supported by the
default C compiler; use -o file.c and compile it with a target toolchain
```

الرسالة هي التعليمة. ولّد C وسلّمه إلى سلسلة أدوات
تعرف الهدف:

```bash
v -os linux -o app.c main.v
```

على مضيف فيه مصرِّف متقاطع مطابق مثبّت، يمكن للأمر نفسه
أن يربط مباشرة؛ `-cc` يختار مصرِّف C، ومتغير البيئة
`VCROSS_COMPILER_NAME` يتجاوز المصرِّف المتقاطع الافتراضي
لجلسة (تشير المساعدة إلى `x86_64-w64-mingw32-gcc` لأهداف Windows
و `clang` لأهداف Linux).

### الهدف الزائف `cross`

`-os cross` يطلب C محمولة بدلاً من ملف تنفيذي:

```bash
v -os cross -o app.c main.v
```

نص المساعدة دقيق في ذلك: V لا تحل `$if` المعتمد على الهدف أثناء التوليد؛
بل تبقي كل فرع وتصدر الشرط كحارس معالج تمهيدي لـ C. تستطيع رؤية الأثر في الملفات المولَّدة - بناء
`-os linux` يحتوي فقط على حرفيات فرع Linux، بينما
بناء `-os cross` يحتوي عليها كلها. الحُرّاس بهذا الشكل:

```c
#if (defined(__linux__) && !defined(__ANDROID__))
...
#else
...
#endif
```

هكذا يُنتج `vc/v.c` التمهيدي: ملف C واحد يستطيع مصرِّف أي منصة
إكماله.

### الكود الخاص بالمنصة

`$if` وقت التصريف: يُصدر فقط الفرع المطابق للهدف.

```v no_run
fn data_dir() string {
	$if windows {
		return 'C:/ProgramData/app'
	} $else $if macos {
		return '/Library/Application Support/app'
	} $else {
		return '/var/lib/app'
	}
}

fn main() {
	println(data_dir())
}
```

الكتلة `v no_run` لأن مخرجاتها تختلف حسب المنصة، وهذا بالضبط المقصود:
فرع المنصة الخاطئة لا يُصدر أبداً، فلا يحتاج البناء المتقاطع أبداً
لتصريف استدعاء السجل على Linux أو استدعاء `epoll` على Windows.

## التعمق أكثر

### بناءات الإنتاج

`-prod` يفعّل تحسينات V ويحوّل معظم التحذيرات إلى أخطاء:

```bash
v -prod -o app main.v
```

النصف الثاني هو الجزء المفيد عملياً: متغير غير مستخدم يكون
تحذيراً في بناء عادي يوقف بناء الإنتاج، فـ `-prod` يعمل أيضاً كبوابة
جودة. أصلح التحذير بدلاً من إسكاته.

يستحق المعرفة قبل الاعتماد عليه:

- وقت التصريف يزداد.
- `-prod` علم بناء، لا وضع تشغيل: ابنِ أولاً، ثم شغّل الملف التنفيذي.
- TinyCC ليس مصرِّف `-prod`؛ تتوقف V بـ `tcc is not allowed with
  -prod`.
- C المحسّنة ما زالت تمر بمصرِّف C لديك. إذا كانت سلسلة الأدوات نفسها
  سيئة الإعداد، فالخطأ خطأ C، لا خطأ V.

### الإعداد وقت البناء

`-d flag=value` يعرّف علماً وقت التصريف، يُقرأ بـ `$d('flag', default)`:

```v
fn version() string {
	return $d('version', 'dev')
}

fn main() {
	println('app ${version()}')
}
```
```output
app dev
```

```bash
v -d version=1.4.2 -o app main.v
```

الآلية نفسها تقود `$if`، بما فيها أعلام موجودة في بعض
البناءات فقط. اللاحقة `?` تعني "قد يكون غير معرّف":

```v
fn main() {
	$if trace ? {
		println('trace on')
	} $else {
		println('trace off')
	}
}
```
```output
trace off
```

شغّله عادياً فيطبع `trace off`؛ و`v -d trace run trace.v` يطبع
`trace on`. علمان معرّفان مسبقاً يأتيان من وضع البناء: `$if prod` صحيح
في بناء `-prod`، و`$if debug` صحيح في بناء `-g`.

### بناءات التصحيح والملفات التعريفية

`-g` يحتفظ بمعلومات التصحيح ويضبط `$if debug`، وهو المكان المناسب
للفحوص المكلفة:

```v
fn main() {
	$if debug {
		println('checks enabled')
	} $else {
		println('checks disabled')
	}
}
```
```output
checks disabled
```

`v -g` يطبع `checks enabled`؛ والبناء العادي يطبع `checks disabled`. التقسيم
نفسه مع `-profile file.txt` يسجّل توقيتات كل دالة - راجع
[الفصل 22](ch22-performance-and-benchmarking.md).

### الخلفيات (Backends)

الخلفية الافتراضية `c`. `v help build` يسرد الأخرى، ونضجها
يتفاوت:

- `-b native` يصرّف إلى شيفرة آلة بلا C. على مضيف amd64 يقتصر
  على Linux/amd64: على Windows يتوقف بـ `the amd64 backend currently
  supports only linux/amd64`.
- `-b js` يصدر JavaScript لبيئة JS مثل Node. راجع `v help
  build-js` لما يدعمه بناؤك - فالخلفية تجريبية و
  ليست كل تراكيب V تنجو من الرحلة.

للنشر، يبقى الافتراضي الآمن خلفية C: تصل إلى كل
منصة تدعمها V، والملف التنفيذي تنفيذي أصلي عادي.

### شحن الملف التنفيذي

خط إصدار لأداة CLI صغيرة:

```bash
set -e
v fmt -verify .
v vet .
v -prod -o dist/app-linux-amd64 -os linux -arch amd64 main.v
v -prod -o dist/app-windows-amd64.exe -os windows -arch amd64 main.v
```

`v fmt -verify` يفشل عندما يحتاج ملف تنسيقاً، و`v vet` يبلّغ عن
تراكيب مشبوهة - كلاهما بوابة جيدة. أرشف كل ملف تنفيذي مع
بصمة تحقق وأعطِ الملفات أسماء يستطيع المستخدم تثبيتها دون README.

الملف التنفيذي الإنتاجي لـ V يحمل بيئة تشغيل V داخله؛ وما ما زال يربطه
هو مكتبة C لنظام التشغيل. الربط الساكن يزيل حتى تلك
الاعتمادية وهو عمل سلسلة أدوات C، تمرره V:

```bash
v -cflags "-static" -o app main.v
```

`-cflags` و `-ldflags` تُمرَّران إلى مصرِّف C حرفياً. على Linux قائم على musl
يمكنك أيضاً تثبيت libc بـ `-musl`، وهو ما يفحصه فرع `$if musl ?`
في كود المكتبة.

### صور الحاويات

بما أن الملف التنفيذي للإصدار مكتفٍ بذاته، فمرحلة التشغيل بسيطة. البناء متعدد المراحل يبقي المصرِّف خارج الصورة النهائية:

```dockerfile ignore
FROM vlang/v:latest AS build
WORKDIR /src
COPY . .
RUN v -prod -o /out/server main.v

FROM alpine:3.20
COPY --from=build /out/server /usr/local/bin/server
CMD ["server"]
```

### تضمين الأصول

الخادم الذي يحتاج ملف CSS وأيقونة favicon أسهل شحناً عندما تعيش
داخل الملف التنفيذي. `v bin2v` يحوّل الملفات إلى مصدر V:

```bash
v bin2v -m main -w assets.v static/style.css static/logo.png
```

الملف المولَّد يحمل كل ملف كثابت:

```v ignore
const style_css = [u8(104), 101, ...]!

fn main() {
	println(style_css.bytestr()) // the original bytes as a string
}
```

`bytestr()` يعيد مصفوفة البايتات إلى `string`. الثوابت المولَّدة
خاصة بوحدتها، فولّدها في الوحدة التي تستخدمها -
عادةً `main`، كما أعلاه. حينها لا مفاجآت للمجلد الحالي في الملف التنفيذي:
الأصول موجودة دائماً.

### تحديث سلسلة الأدوات

`v up` يحدّث المصرِّف إلى أحدث إصدار من مستودع V، و
يفحص TinyCC المرفق في أثناء ذلك:

```bash
v up
```

شغّله بين الإصدارات، لا في منتصف إصدار - فالمصرِّف الجديد قد يضيف
تحذيرات يحوّلها بناء `-prod` إلى أخطاء.

## أخطاء شائعة

| الخطأ | ما يحدث | الإصلاح |
|---|---|---|
| الربط المتقاطع لنظام آخر بلا سلسلة أدوات هدف | `linking target linux/amd64 from host windows/amd64 is not supported by the default C compiler` | `-o app.c` وابنِ بسلسلة أدوات الهدف، أو ابنِ على الهدف |
| `-os linux -arch arm64` من مضيف Windows | جذر النظام المرفق فيه ملفات تشغيل x86_64 فقط | ابنِ لـ arm64 على الهدف أو في CI |
| توقع أن `-os` يشغّل الملف التنفيذي | البناء المتقاطع ينتج ملفاً لا يمكنك تشغيله على المضيف | شغّله على الهدف (أو محاكٍ) |
| `-prod` مع TinyCC الافتراضي | `tcc is not allowed with -prod` | استخدم gcc أو clang |
| مخرجات معتمدة على المنصة في اختبار | المخرجات المتوقعة تختلف حسب نظام التشغيل | اختبر فروع كل منصة بـ `$if` وأكّد لكل فرع |
| الالتزام قبل التنسيق | `v fmt -verify` يفشل خط الأنابيب | شغّل `v fmt -w .` |

## مرجع

| العلمة / الأمر | المعنى |
|---|---|
| `-o path` | مسار المخرجات؛ المجلدات الأم تُنشأ |
| `-os <os>` | نظام التشغيل الهدف |
| `-os cross` | C محمولة، كل فروع `$if` تُبقى كحُرّاس |
| `-arch <arch>` | معمارية المعالج الهدف |
| `-cc <compiler>` | مصرِّف C المستخدم |
| `-prod` | بناء محسّن؛ معظم التحذيرات تصبح أخطاء |
| `-g` | بناء تصحيح؛ يضبط `$if debug` |
| `-d flag[=value]` | تعريف وقت التصريف، يُقرأ بـ `$d` |
| `-gc <mode>` | اختيار جامع القمامة؛ `-gc none` يعطّله |
| `-cflags <flag>` | مرّر علماً إلى مصرِّف C |
| `-ldflags <flag>` | مرّر علماً إلى الرابط |
| `-musl` / `-glibc` | ثبّت libc الهدف |
| `-b <backend>` | `c` (افتراضي)، `native`، `js`، ... |
| `v bin2v` | ضمّن الملفات كمصدر V |
| `v up` | حدّث مصرِّف V |
| `v fmt -verify .` / `v vet .` | بوابتا التنسيق والفحص |

## تمارين

1. صرّف متقاطعاً "hello, world" لـ Windows من جهازك، وافحص
   نوع الملف التنفيذي بـ `file app.exe`.
2. أضف تعريف `-d version=` إلى برنامج واطبعه من `$d`.
3. اكتب برنامجاً يطبع نظام التشغيل الذي *صُرِّف* له، وابنِه لهدفين
   إلى مخرجات `.c`، واعثر على الفرع المختار في كل ملف
   مولَّد.
